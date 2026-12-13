import 'dart:async';
import 'dart:collection';
import 'dart:math' show max;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'audio_updates.dart';
import 'narration_script.dart';

/// Joue la bande-son décidée par [NarrationScript] : phrases du narrateur,
/// bruitages et musique d'ambiance de la nuit.
///
/// Chaque phrase est lue depuis son fichier audio
/// (`assets/audio/voice/<langue>/<nom>.mp3`, voir tool/audio/README.md ;
/// test/services/voice_assets_test.dart vérifie qu'aucun ne manque), ou
/// depuis sa version plus récente téléchargée par [AudioUpdates].
/// Un fichier absent est simplement passé sous silence, comme la musique
/// et les bruitages.
///
/// Les étapes sont jouées une par une, dans l'ordre : une phrase ne coupe
/// jamais la précédente. Pendant qu'une phrase est lue, la musique baisse.
/// Aucune erreur audio (plugin absent, fichier illisible...) ne remonte :
/// le son ne doit jamais bloquer la partie.
class SoundService {
  /// Pendant une phrase, la musique tombe à cette fraction de son volume.
  static const _duckRatio = 0.35;

  /// Filet de sécurité : un fichier qui ne signale jamais
  /// sa fin ne doit pas bloquer la suite de la nuit.
  static const _clipTimeout = Duration(seconds: 30);

  bool _voiceEnabled = true;
  bool _musicEnabled = true;
  double _musicVolume = 0.35;
  double _sfxVolume = 1;
  String _languageCode = 'fr';

  final _queue = Queue<SoundAction>();
  bool _running = false;

  /// Incrémenté par [stop] : la séquence en cours s'arrête dès la fin de
  /// son étape actuelle.
  int _generation = 0;

  /// Complété pour couper net l'étape en cours (phrase, pause).
  Completer<void> _interrupt = Completer<void>();

  /// Vrai entre StartMusic et StopMusic, que la musique soit activée ou
  /// non : la réactiver en pleine nuit la fait repartir.
  bool _musicWanted = false;
  bool _musicPlaying = false;
  bool _suspended = false;
  bool _ducked = false;
  double _currentMusicVolume = 0;
  Timer? _fadeTimer;

  AudioPlayer? _voicePlayer;
  AudioPlayer? _musicPlayer;
  Set<String>? _audioAssets;
  bool _disposed = false;

  final AudioUpdates _updates;

  SoundService({AudioUpdates? updates})
      : _updates = updates ?? AudioUpdates.instance;

  void configure({
    required bool voiceEnabled,
    required bool musicEnabled,
    double musicVolume = 0.35,
    double sfxVolume = 1,
  }) {
    if (_voiceEnabled && !voiceEnabled) _cutCurrentClip();
    _voiceEnabled = voiceEnabled;
    _musicEnabled = musicEnabled;
    _sfxVolume = sfxVolume;
    if (musicVolume != _musicVolume) {
      _musicVolume = musicVolume;
      // Réglé pendant que la musique joue : on l'entend changer.
      if (_musicPlaying) {
        _fadeMusicTo(_musicLevel, const Duration(milliseconds: 200));
      }
    }
    _updateMusic();
  }

  /// Langue des phrases du narrateur (dossier `assets/audio/voice/<langue>/`).
  void setLanguage(String languageCode) {
    _languageCode = languageCode;
  }

  /// Ajoute [actions] à la suite de ce qui reste à jouer.
  void play(List<SoundAction> actions) {
    if (_disposed || actions.isEmpty) return;
    _queue.addAll(actions);
    _run();
  }

  /// Coupe tout : phrase en cours, file d'attente et musique.
  void stop() {
    _generation++;
    _queue.clear();
    _running = false;
    _cutCurrentClip();
    _musicWanted = false;
    _updateMusic();
  }

  /// L'app passe en arrière-plan : la musique s'arrête, elle reprendra
  /// avec [resume].
  void suspend() {
    _suspended = true;
    _updateMusic();
  }

  void resume() {
    _suspended = false;
    _updateMusic();
  }

  void dispose() {
    stop();
    _disposed = true;
    _fadeTimer?.cancel();
    _ignoreErrors(_voicePlayer?.dispose());
    _ignoreErrors(_musicPlayer?.dispose());
  }

  // -------------------------------------------------------------------------
  // File d'attente
  // -------------------------------------------------------------------------

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    final generation = _generation;
    while (_queue.isNotEmpty && generation == _generation && !_disposed) {
      final action = _queue.removeFirst();
      try {
        await _perform(action);
      } catch (e) {
        debugPrint('SoundService : $action a échoué ($e)');
      }
    }
    if (generation == _generation) _running = false;
  }

  Future<void> _perform(SoundAction action) async {
    switch (action) {
      // La musique démarre ou s'arrête en fond : la narration n'attend pas
      // la fin du fondu (ni un lecteur lent à démarrer).
      case StartMusic():
        _musicWanted = true;
        unawaited(_updateMusic());
      case StopMusic():
        _musicWanted = false;
        unawaited(_updateMusic());
      case Pause(:final duration):
        if (_voiceEnabled) await _interruptible(Future.delayed(duration));
      case PlaySfx(:final effect):
        // Volume à zéro : bruitages coupés.
        if (_sfxVolume <= 0) return;
        final source = await _findSource(AudioPaths.sfx(effect));
        if (source != null) {
          await _withMusicDucked(() => _playClip(source, volume: _sfxVolume));
        }
      case SpeakCue(:final cue):
        if (!_voiceEnabled) return;
        final source =
            await _findSource(AudioPaths.voice(_languageCode, cue));
        if (source != null) await _withMusicDucked(() => _playClip(source));
    }
  }

  Future<void> _interruptible(Future<void> future) =>
      Future.any([future, _interrupt.future]);

  void _cutCurrentClip() {
    _interrupt.complete();
    _interrupt = Completer<void>();
    _ignoreErrors(_voicePlayer?.stop());
  }

  // -------------------------------------------------------------------------
  // Fichiers audio
  // -------------------------------------------------------------------------

  /// Fichier à lire pour [basePath] (chemin sans extension) : sa version
  /// téléchargée si elle existe, sinon l'asset embarqué avec la première
  /// extension disponible, ou null si aucun fichier n'a été ajouté pour lui.
  Future<Source?> _findSource(String basePath) async {
    final track = _updates.trackFor(basePath);
    if (track != null) return DeviceFileSource(track.file.path);
    final assets = _audioAssets ??= await _loadAudioAssets();
    for (final ext in AudioPaths.extensions) {
      final key = '$basePath.$ext';
      if (assets.contains(key)) return _source(key);
    }
    return null;
  }

  static Future<Set<String>> _loadAudioAssets() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      return manifest
          .listAssets()
          .where((a) => a.startsWith('assets/audio/'))
          .toSet();
    } catch (_) {
      return {};
    }
  }

  /// AudioCache (utilisé par AssetSource) ajoute lui-même le "assets/".
  static AssetSource _source(String assetKey) =>
      AssetSource(assetKey.substring('assets/'.length));

  Future<AudioPlayer> _createPlayer(ReleaseMode releaseMode) async {
    final player = AudioPlayer();
    // Sans prise du "focus audio" : la voix et la musique de l'app se
    // mélangent au lieu de s'interrompre.
    await player.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
    await player.setReleaseMode(releaseMode);
    return player;
  }

  Future<void> _playClip(Source source, {double volume = 1}) async {
    final player = _voicePlayer ??= await _createPlayer(ReleaseMode.stop);
    // Voix et bruitages partagent ce lecteur : chacun son volume.
    await player.setVolume(volume);
    // Écouté avant play() pour ne pas rater la fin d'un clip très court.
    // Le then<void> est indispensable : sous le type Stream<void>, c'est un
    // Stream<AudioEvent>, et un onTimeout qui ne renvoie rien planterait.
    final completed = player.onPlayerComplete.first
        .then<void>((_) {})
        .timeout(_clipTimeout, onTimeout: () {})
        .catchError((Object _) {});
    await player.play(source);
    await _interruptible(completed);
  }

  // -------------------------------------------------------------------------
  // Musique d'ambiance
  // -------------------------------------------------------------------------

  Future<void> _updateMusic() async {
    final shouldPlay =
        _musicWanted && _musicEnabled && !_suspended && !_disposed;
    if (shouldPlay == _musicPlaying) return;
    _musicPlaying = shouldPlay;

    if (!shouldPlay) {
      _fadeMusicTo(0, const Duration(milliseconds: 2500),
          then: () => _ignoreErrors(_musicPlayer?.stop()));
      return;
    }

    try {
      final source = await _findSource(AudioPaths.music);
      if (source == null || !_musicPlaying) return;
      final player = _musicPlayer ??= await _createPlayer(ReleaseMode.loop);
      _fadeTimer?.cancel();
      _currentMusicVolume = 0;
      await player.setVolume(0);
      await player.play(source);
      if (!_musicPlaying) {
        // Arrêtée pendant qu'on la lançait.
        await player.stop();
        return;
      }
      _fadeMusicTo(_musicLevel, const Duration(seconds: 3));
    } catch (e) {
      debugPrint('SoundService : musique impossible à lancer ($e)');
    }
  }

  double get _musicLevel =>
      _ducked ? _musicVolume * _duckRatio : _musicVolume;

  Future<void> _withMusicDucked(Future<void> Function() body) async {
    _ducked = true;
    if (_musicPlaying) {
      _fadeMusicTo(_musicLevel, const Duration(milliseconds: 400));
    }
    try {
      await body();
    } finally {
      _ducked = false;
      if (_musicPlaying) {
        _fadeMusicTo(_musicLevel, const Duration(milliseconds: 1200));
      }
    }
  }

  /// Fondu par petits paliers. Un nouveau fondu annule le précédent, y
  /// compris son [then] (un arrêt prévu n'a plus lieu si la musique est
  /// relancée entre-temps).
  void _fadeMusicTo(double target, Duration duration, {VoidCallback? then}) {
    _fadeTimer?.cancel();
    final player = _musicPlayer;
    if (player == null) return;
    const tick = Duration(milliseconds: 50);
    final steps = max(1, duration.inMilliseconds ~/ tick.inMilliseconds);
    final start = _currentMusicVolume;
    var step = 0;
    _fadeTimer = Timer.periodic(tick, (timer) {
      step++;
      _currentMusicVolume = start + (target - start) * step / steps;
      _ignoreErrors(player.setVolume(_currentMusicVolume));
      if (step >= steps) {
        timer.cancel();
        then?.call();
      }
    });
  }

  static void _ignoreErrors(Future<void>? future) {
    future?.catchError((Object e) {
      debugPrint('SoundService : $e');
    });
  }
}
