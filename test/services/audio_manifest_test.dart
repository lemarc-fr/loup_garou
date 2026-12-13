import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/audio/update_manifest.dart';

/// Le manifeste dit aux apps installées quelles pistes télécharger (voir
/// lib/services/audio_updates.dart) : il doit décrire exactement les
/// fichiers de assets/audio/.
void main() {
  test('assets/audio/manifest.json est à jour', () {
    expect(File(manifestPath).readAsStringSync(), buildManifest(),
        reason: 'Lance : dart run tool/audio/update_manifest.dart');
  });
}
