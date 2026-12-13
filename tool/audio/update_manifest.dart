// Écrit assets/audio/manifest.json : la liste des pistes audio de l'app avec
// leur empreinte SHA-256.
//
//   dart run tool/audio/update_manifest.dart
//
// À relancer après chaque ajout ou modification d'un fichier dans
// assets/audio/ (test/services/audio_manifest_test.dart le vérifie). Une
// fois poussé sur la branche main de GitHub, ce manifeste dit aux apps déjà
// installées quelles pistes télécharger (voir lib/services/audio_updates.dart).

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

const manifestPath = 'assets/audio/manifest.json';
const audioExtensions = ['mp3', 'm4a', 'wav'];

/// Contenu attendu du manifeste, d'après les fichiers de assets/audio/.
String buildManifest({String root = '.'}) {
  final dir = Directory('$root/assets/audio');
  final files = <String, Map<String, Object>>{};
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final path = entity.path
        .substring(root.length + 1)
        .replaceAll(Platform.pathSeparator, '/');
    final ext = path.split('.').last.toLowerCase();
    if (!audioExtensions.contains(ext)) continue;
    final bytes = entity.readAsBytesSync();
    files[path] = {
      'sha256': sha256.convert(bytes).toString(),
      'size': bytes.length,
    };
  }
  final sorted = {
    for (final key in files.keys.toList()..sort()) key: files[key]!,
  };
  return '${const JsonEncoder.withIndent('  ').convert({
        'format': 1,
        'files': sorted,
      })}\n';
}

void main() {
  final content = buildManifest();
  final file = File(manifestPath);
  if (file.existsSync() && file.readAsStringSync() == content) {
    stdout.writeln('$manifestPath est déjà à jour.');
    return;
  }
  file.writeAsStringSync(content);
  final count = (jsonDecode(content)['files'] as Map).length;
  stdout.writeln('$manifestPath mis à jour ($count pistes).');
}
