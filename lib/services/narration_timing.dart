import 'package:flutter/services.dart';

import 'audio_updates.dart';
import 'mp3_duration.dart';
import 'narration_script.dart';

/// Combien de temps le narrateur met à dire une étape (voir
/// NarrationScript), d'après la longueur réelle de ses fichiers audio.
/// Sert à caler l'écran « tu peux te rendormir » sur la phrase entendue.
abstract final class NarrationTiming {
  /// Durées déjà lues (null : fichier absent ou illisible), par fichier et
  /// version téléchargée. On garde la valeur et non le Future : un même
  /// calcul peut être attendu ailleurs.
  static final Map<String, Duration?> _clips = {};

  /// Durée de l'étape [actions] dans la langue [languageCode] : les
  /// phrases et les silences, pas la musique ni les bruitages.
  static Future<Duration> of(List<SoundAction> actions, String languageCode,
      {AssetBundle? bundle, AudioUpdates? updates}) async {
    var total = Duration.zero;
    for (final action in actions) {
      switch (action) {
        case Pause(:final duration):
          total += duration;
        case SpeakCue(:final cue):
          total += await clip(languageCode, cue,
                  bundle: bundle, updates: updates) ??
              Duration.zero;
        case PlaySfx():
        case StartMusic():
        case StopMusic():
          break;
      }
    }
    return total;
  }

  /// Durée de la phrase [cue] : celle de sa version téléchargée par
  /// [AudioUpdates] si elle existe, sinon celle du mp3 embarqué.
  static Future<Duration?> clip(String languageCode, NarrationCue cue,
      {AssetBundle? bundle, AudioUpdates? updates}) async {
    final base = AudioPaths.voice(languageCode, cue);
    final track = (updates ?? AudioUpdates.instance).trackFor(base);
    final key = track == null ? '$base.mp3' : '${track.key}#${track.sha256}';
    if (_clips.containsKey(key)) return _clips[key];
    Duration? duration;
    try {
      final Uint8List bytes;
      if (track != null) {
        bytes = await track.file.readAsBytes();
      } else {
        final data = await (bundle ?? rootBundle).load(key);
        bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      }
      duration = mp3Duration(bytes);
    } catch (_) {
      duration = null;
    }
    return _clips[key] = duration;
  }
}
