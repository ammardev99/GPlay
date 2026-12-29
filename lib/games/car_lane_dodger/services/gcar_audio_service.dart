import 'package:flame_audio/flame_audio.dart';

import '../utils/gcar_constants.dart';

class GcarAudioService {
  GcarAudioService._();
  static final GcarAudioService instance = GcarAudioService._();

  static const String _audioPrefix = 'assets/games/car_lane_dodger/audio/';

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _initialized = false;
  bool _bgmPlaying = false;
  bool _starting = false;

  // ignore: unnecessary_getters_setters
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get bgmPlaying => _bgmPlaying;

  Future<void> init() async {
    if (_initialized) return;
    // NOTE: audioCache.prefix is global shared state with knife_hit's
    // AudioService. We re-set it defensively before each play call.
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
      await FlameAudio.bgm.play(GcarAudio.bgm, volume: 0.4);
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

  Future<void> _playSfx(String file, {double volume = 1.0}) async {
    if (!_soundEnabled) return;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix; // defensive
      await FlameAudio.play(file, volume: volume);
    } catch (_) {
      // Missing file — never crash the game over audio.
    }
  }

  Future<void> laneSwitch() => _playSfx(GcarAudio.laneSwitch);
  Future<void> crash()      => _playSfx(GcarAudio.crash, volume: 1.2);
}