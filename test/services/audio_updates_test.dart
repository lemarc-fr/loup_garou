import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:thiercelieux/services/audio_updates.dart';

const base = AudioUpdates.remoteBase;
const night = 'assets/audio/music/night.mp3';
const voyante = 'assets/audio/voice/fr/wakeVoyante.mp3';

Map<String, Object> entry(List<int> bytes) =>
    {'sha256': sha256.convert(bytes).toString(), 'size': bytes.length};

String manifest(Map<String, List<int>> files) => jsonEncode({
      'format': 1,
      'files': {for (final e in files.entries) e.key: entry(e.value)},
    });

/// Manifeste embarqué dans l'app.
class FakeBundle extends CachingAssetBundle {
  final String manifestJson;
  FakeBundle(this.manifestJson);

  @override
  Future<ByteData> load(String key) async {
    if (key != AudioUpdates.manifestKey) throw StateError('absent : $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(manifestJson)));
  }
}

/// Faux GitHub : [files] publiés, et la liste des URL demandées.
class FakeGitHub {
  Map<String, List<int>> files;
  final requests = <String>[];
  bool offline = false;
  FakeGitHub(this.files);

  http.Client get client => MockClient((request) async {
        final url = request.url.toString();
        requests.add(url);
        if (offline) throw const SocketException('hors ligne');
        if (url == '$base${AudioUpdates.manifestKey}') {
          return http.Response(manifest(files), 200);
        }
        final bytes = files[url.substring(base.length)];
        return bytes == null
            ? http.Response('', 404)
            : http.Response.bytes(bytes, 200);
      });
}

void main() {
  late Directory dir;
  final bundled = {night: [1, 1, 1], voyante: [2, 2, 2]};

  setUp(() => dir = Directory.systemTemp.createTempSync('audio_updates'));
  tearDown(() => dir.deleteSync(recursive: true));

  AudioUpdates updates(FakeGitHub github, {Map<String, List<int>>? embedded}) =>
      AudioUpdates(
        client: github.client,
        directory: () async => dir,
        bundle: FakeBundle(manifest(embedded ?? bundled)),
        enabled: true,
      );

  test('rien de nouveau sur GitHub : rien de téléchargé', () async {
    final github = FakeGitHub(Map.of(bundled));
    final u = updates(github);
    await u.start();
    expect(github.requests, ['$base${AudioUpdates.manifestKey}']);
    expect(u.trackFor('assets/audio/music/night'), isNull);
  });

  test('piste modifiée ou ajoutée : téléchargée et jouée à la place',
      () async {
    const howl = 'assets/audio/sfx/howl.mp3';
    final github = FakeGitHub({...bundled, night: [9, 9], howl: [7]});
    final u = updates(github);
    await u.start();

    final track = u.trackFor('assets/audio/music/night')!;
    expect(track.file.readAsBytesSync(), [9, 9]);
    expect(u.trackFor('assets/audio/sfx/howl')!.file.readAsBytesSync(), [7]);
    expect(u.trackFor('assets/audio/voice/fr/wakeVoyante'), isNull);
  });

  test('hors ligne au lancement suivant : les pistes téléchargées restent',
      () async {
    final github = FakeGitHub({...bundled, night: [9, 9]});
    await updates(github).start();

    github.offline = true;
    final u = updates(github);
    await u.start();
    expect(u.trackFor('assets/audio/music/night')!.file.readAsBytesSync(),
        [9, 9]);
  });

  test('déjà téléchargée : pas retéléchargée', () async {
    final github = FakeGitHub({...bundled, night: [9, 9]});
    await updates(github).start();
    github.requests.clear();
    await updates(github).start();
    expect(github.requests, ['$base${AudioUpdates.manifestKey}']);
  });

  test('fichier corrompu (empreinte fausse) : ignoré', () async {
    final github = FakeGitHub({...bundled, night: [9, 9]});
    final client = MockClient((request) async {
      final url = request.url.toString();
      if (url.endsWith('manifest.json')) {
        return http.Response(manifest(github.files), 200);
      }
      return http.Response.bytes([6, 6], 200); // même taille, autre contenu
    });
    final u = AudioUpdates(
      client: client,
      directory: () async => dir,
      bundle: FakeBundle(manifest(bundled)),
      enabled: true,
    );
    await u.start();
    expect(u.trackFor('assets/audio/music/night'), isNull);
  });

  test('pistes inconnues de cette version ou chemins douteux : ignorés',
      () async {
    final github = FakeGitHub({
      ...bundled,
      'assets/audio/voice/de/wakeVoyante.mp3': [1],
      'assets/audio/music/../../../evil.mp3': [1],
      'README.md': [1],
    });
    await updates(github).start();
    expect(github.requests, ['$base${AudioUpdates.manifestKey}']);
  });

  test('retirée de GitHub ou embarquée par une mise à jour de l\'app : '
      'la piste téléchargée est oubliée', () async {
    final github = FakeGitHub({...bundled, night: [9, 9]});
    await updates(github).start();
    final file = File('${dir.path}/$night');
    expect(file.existsSync(), isTrue);

    // Nouvelle version de l'app, qui embarque cette piste : même hors
    // ligne, la piste embarquée reprend la main.
    github.offline = true;
    final u = updates(github, embedded: {...bundled, night: [9, 9]});
    await u.start();
    expect(u.trackFor('assets/audio/music/night'), isNull);
    expect(file.existsSync(), isFalse);
  });

  test('autre extension publiée pour une piste : elle remplace l\'embarquée',
      () async {
    const m4a = 'assets/audio/music/night.m4a';
    final github = FakeGitHub({voyante: bundled[voyante]!, m4a: [5]});
    final u = updates(github);
    await u.start();
    expect(u.trackFor('assets/audio/music/night')!.key, m4a);
  });
}
