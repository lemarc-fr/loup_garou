import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../l10n/app_localizations.dart';
import 'narration_script.dart';

/// Chemins des pistes audio, sans extension (voir tool/audio/README.md).
abstract final class AudioPaths {
  static String voice(String languageCode, NarrationCue cue) =>
      'assets/audio/voice/$languageCode/${cue.name}';
  static String sfx(SoundEffect effect) => 'assets/audio/sfx/${effect.name}';
  static const music = 'assets/audio/music/night';

  /// Par ordre de préférence. mp3 d'abord ; pas d'ogg, illisible sur iOS.
  static const extensions = ['mp3', 'm4a', 'wav'];

  /// Toutes les pistes que cette version de l'app sait jouer.
  static final Set<String> all = {
        for (final locale in AppLocalizations.supportedLocales)
          for (final cue in NarrationCue.values)
            voice(locale.languageCode, cue),
        for (final effect in SoundEffect.values) sfx(effect),
        music,
      };
}

/// Piste téléchargée qui remplace celle embarquée dans l'app.
class AudioTrack {
  final String key;
  final File file;
  final String sha256;

  const AudioTrack(this.key, this.file, this.sha256);
}

/// Pistes audio publiées sur GitHub après la sortie de l'app.
///
/// Les pistes embarquées (assets/audio/) suffisent pour jouer, même hors
/// ligne. Au démarrage, [start] lit en plus le manifeste de la branche
/// main sur raw.githubusercontent.com (assets/audio/manifest.json, écrit
/// par tool/audio/update_manifest.dart) et télécharge chaque piste nouvelle
/// ou différente de celle embarquée. Elles sont gardées dans le dossier de
/// l'app et jouées à la place des pistes embarquées, y compris aux
/// lancements suivants, hors ligne.
///
/// Seules les pistes que cette version sait jouer sont téléchargées (voir
/// [AudioPaths.all]), et chacune est vérifiée par sa taille et son
/// empreinte SHA-256. Aucune erreur ne remonte : sans réseau, l'app garde
/// simplement ce qu'elle a.
///
/// Rien à faire sur le web : le site est reconstruit et redéployé à chaque
/// push (.github/workflows/build_web.yml), il a donc déjà les dernières
/// pistes.
class AudioUpdates {
  static const remoteBase =
      'https://raw.githubusercontent.com/lemarc-fr/loup_garou/main/';
  static const manifestKey = 'assets/audio/manifest.json';

  /// Version du format de manifeste comprise par l'app. Un manifeste plus
  /// récent est ignoré.
  static const supportedFormat = 1;
  static const maxFileSize = 20 * 1024 * 1024;

  static final AudioUpdates instance = AudioUpdates();

  final http.Client? _client;
  final Future<Directory> Function() _directory;
  final AssetBundle? _bundle;
  final bool enabled;

  AudioUpdates({
    http.Client? client,
    Future<Directory> Function()? directory,
    AssetBundle? bundle,
    bool? enabled,
  })  : _client = client,
        _directory = directory ?? _defaultDirectory,
        _bundle = bundle,
        enabled = enabled ?? !kIsWeb;

  static Future<Directory> _defaultDirectory() async =>
      Directory('${(await getApplicationSupportDirectory()).path}/audio_updates');

  /// Chemin sans extension (ex. `assets/audio/music/night`) → piste
  /// téléchargée.
  final Map<String, AudioTrack> _tracks = {};

  Future<void>? _started;

  /// Piste téléchargée à jouer à la place de [basePath] (chemin sans
  /// extension), ou null : jouer la piste embarquée.
  AudioTrack? trackFor(String basePath) => _tracks[basePath];

  /// Lance (une seule fois) la reprise des pistes déjà téléchargées puis
  /// la recherche de nouvelles pistes. Se termine quand tout est fini ;
  /// inutile de l'attendre pour jouer.
  Future<void> start() => _started ??= _start();

  Future<void> _start() async {
    if (!enabled) return;
    try {
      final dir = await _directory();
      final bundled = await _bundledManifest();
      final index = await _loadIndex(dir);
      await _restore(dir, bundled, index);
      await _checkRemote(dir, bundled, index);
    } catch (e) {
      debugPrint('AudioUpdates : $e');
    }
  }

  // -------------------------------------------------------------------------
  // Pistes déjà téléchargées
  // -------------------------------------------------------------------------

  /// Reprend les pistes téléchargées lors d'un lancement précédent, avant
  /// tout accès au réseau.
  Future<void> _restore(Directory dir, Map<String, String> bundled,
      Map<String, _IndexEntry> index) async {
    for (final MapEntry(:key, value: entry) in index.entries.toList()) {
      final file = _fileFor(dir, key);
      // L'app a été mise à jour avec une autre version de la piste
      // embarquée : elle est au moins aussi récente que celle téléchargée.
      final outdated = bundled[key] != entry.replaces;
      if (outdated || !_isUsable(key) || !file.existsSync()) {
        _forget(dir, index, key);
      } else {
        _register(key, file, entry.sha256);
      }
    }
    await _saveIndex(dir, index);
  }

  void _register(String key, File file, String sha) {
    final base = _basePath(key);
    final current = _tracks[base];
    // Deux extensions pour la même piste : la préférée l'emporte.
    if (current == null ||
        current.key == key ||
        _extensionRank(key) < _extensionRank(current.key)) {
      _tracks[base] = AudioTrack(key, file, sha);
    }
  }

  void _forget(Directory dir, Map<String, _IndexEntry> index, String key) {
    index.remove(key);
    if (!_isUsable(key)) return;
    final base = _basePath(key);
    if (_tracks[base]?.key == key) _tracks.remove(base);
    final file = _fileFor(dir, key);
    if (file.existsSync()) {
      try {
        file.deleteSync();
      } catch (_) {}
    }
  }

  // -------------------------------------------------------------------------
  // Nouvelles pistes
  // -------------------------------------------------------------------------

  Future<void> _checkRemote(Directory dir, Map<String, String> bundled,
      Map<String, _IndexEntry> index) async {
    final client = _client ?? http.Client();
    try {
      final response = await client
          .get(Uri.parse('$remoteBase$manifestKey'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return;
      final remote = _parseManifest(utf8.decode(response.bodyBytes));
      if (remote == null) return;

      final wanted = {
        for (final MapEntry(:key, :value) in remote.entries)
          if (_isUsable(key) && bundled[key] != value.sha256) key: value,
      };
      // Retirées de GitHub, ou redevenues identiques à celles embarquées.
      for (final key in index.keys.toList()) {
        if (!wanted.containsKey(key)) _forget(dir, index, key);
      }
      await _saveIndex(dir, index);

      for (final MapEntry(:key, value: entry) in wanted.entries) {
        if (index[key]?.sha256 == entry.sha256 &&
            _fileFor(dir, key).existsSync()) {
          continue;
        }
        if (await _download(client, dir, key, entry)) {
          index[key] = _IndexEntry(entry.sha256, bundled[key]);
          await _saveIndex(dir, index);
          _register(key, _fileFor(dir, key), entry.sha256);
          debugPrint('AudioUpdates : $key mis à jour');
        }
      }
    } finally {
      if (_client == null) client.close();
    }
  }

  Future<bool> _download(http.Client client, Directory dir, String key,
      _RemoteEntry entry) async {
    try {
      if (entry.size > maxFileSize) return false;
      final response = await client
          .get(Uri.parse('$remoteBase$key'))
          .timeout(const Duration(minutes: 2));
      final bytes = response.bodyBytes;
      if (response.statusCode != 200 ||
          bytes.length != entry.size ||
          sha256.convert(bytes).toString() != entry.sha256) {
        return false;
      }
      final file = _fileFor(dir, key);
      await file.parent.create(recursive: true);
      // Écrit à côté puis renommé : jamais de piste à moitié écrite.
      final part = File('${file.path}.part');
      await part.writeAsBytes(bytes, flush: true);
      await part.rename(file.path);
      return true;
    } catch (e) {
      debugPrint('AudioUpdates : $key non téléchargé ($e)');
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // Manifestes et index
  // -------------------------------------------------------------------------

  Future<Map<String, String>> _bundledManifest() async {
    try {
      final text = await (_bundle ?? rootBundle).loadString(manifestKey);
      return {
        for (final MapEntry(:key, :value)
            in (_parseManifest(text) ?? const {}).entries)
          key: value.sha256,
      };
    } catch (_) {
      return const {};
    }
  }

  static Map<String, _RemoteEntry>? _parseManifest(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      if (json['format'] != supportedFormat) return null;
      final files = json['files'] as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in files.entries)
          if (value case {'sha256': final String sha, 'size': final int size})
            key: _RemoteEntry(sha, size),
      };
    } catch (_) {
      return null;
    }
  }

  /// Pistes déjà téléchargées : `{clé: {sha256, replaces}}`, où replaces
  /// est l'empreinte de la piste embarquée qu'elle remplace (null si
  /// aucune).
  static Future<Map<String, _IndexEntry>> _loadIndex(Directory dir) async {
    try {
      final file = File('${dir.path}/index.json');
      if (!file.existsSync()) return {};
      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in json.entries)
          if (value case {'sha256': final String sha})
            key: _IndexEntry(sha, value['replaces'] as String?),
      };
    } catch (_) {
      return {};
    }
  }

  static Future<void> _saveIndex(
      Directory dir, Map<String, _IndexEntry> index) async {
    try {
      await dir.create(recursive: true);
      final file = File('${dir.path}/index.json');
      await file.writeAsString(jsonEncode({
        for (final MapEntry(:key, :value) in index.entries)
          key: {'sha256': value.sha256, 'replaces': value.replaces},
      }));
    } catch (e) {
      debugPrint('AudioUpdates : index non enregistré ($e)');
    }
  }

  // -------------------------------------------------------------------------
  // Chemins
  // -------------------------------------------------------------------------

  /// Une piste que cette version sait jouer. Écarte aussi toute clé
  /// fantaisiste (« ../ »...) : seuls des chemins connus sont écrits.
  static bool _isUsable(String key) {
    final ext = key.split('.').last;
    return AudioPaths.extensions.contains(ext) &&
        AudioPaths.all.contains(_basePath(key));
  }

  static String _basePath(String key) =>
      key.substring(0, key.lastIndexOf('.'));

  static int _extensionRank(String key) =>
      AudioPaths.extensions.indexOf(key.split('.').last);

  static File _fileFor(Directory dir, String key) =>
      File('${dir.path}/$key');
}

class _RemoteEntry {
  final String sha256;
  final int size;
  const _RemoteEntry(this.sha256, this.size);
}

class _IndexEntry {
  final String sha256;
  final String? replaces;
  const _IndexEntry(this.sha256, this.replaces);
}
