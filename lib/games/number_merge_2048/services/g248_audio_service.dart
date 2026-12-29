import 'package:flame_audio/flame_audio.dart';

import '../utils/g248_constants.dart';

/// Audio for 2048.
///
/// [AudioPool] for `slide` — fires on every swipe, must overlap when
/// swipes come in rapid succession. Same for `merge`.
class G248AudioService {
  G248AudioService._();
  static final G248AudioService instance = G248AudioService._();

  static const String _audioPrefix = 'assets/games/number_merge_2048/audio/';

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _initialized = false;
  bool _bgmPlaying = false;
  bool _starting = false;

  AudioPool? _slidePool;
  AudioPool? _mergePool;

  // ignore: unnecessary_getters_setters
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get bgmPlaying => _bgmPlaying;

  Future<void> init() async {
    if (_initialized) return;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix;
      _slidePool = await FlameAudio.createPool(
        G248Audio.slide,
        minPlayers: 2,
        maxPlayers: 4,
      );
      _mergePool = await FlameAudio.createPool(
        G248Audio.merge,
        minPlayers: 2,
        maxPlayers: 4,
      );
    } catch (_) {
      _slidePool = null;
      _mergePool = null;
    }
    _initialized = true;
  }

  set soundEnabled(bool value) => _soundEnabled = value;

  set musicEnabled(bool value) {
    _musicEnabled = value;
    if (!value && _bgmPlaying) stopBgm();
  }

  Future<void> startBgm() async {
    if (!_musicEnabled || _bgmPlaying || _starting) return;
    _starting = true;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix;
      await FlameAudio.bgm.initialize();
      await FlameAudio.bgm.play(G248Audio.bgm, volume: 0.35);
      _bgmPlaying = true;
    } catch (_) {
      _bgmPlaying = false;
    } finally {
      _starting = false;
    }
  }

  Future<void> stopBgm() async {
    if (!_bgmPlaying) return;
    try {
      await FlameAudio.bgm.stop();
    } catch (_) {}
    _bgmPlaying = false;
  }

  Future<void> slide() async {
    if (!_soundEnabled) return;
    try {
      await _slidePool?.start();
    } catch (_) {}
  }

  Future<void> merge() async {
    if (!_soundEnabled) return;
    try {
      await _mergePool?.start();
    } catch (_) {}
  }

  Future<void> _playOnce(String file, {double volume = 1.0}) async {
    if (!_soundEnabled) return;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix;
      await FlameAudio.play(file, volume: volume);
    } catch (_) {}
  }

  Future<void> lose() => _playOnce(G248Audio.lose, volume: 1.0);
  Future<void> win()  => _playOnce(G248Audio.win, volume: 1.2);
}