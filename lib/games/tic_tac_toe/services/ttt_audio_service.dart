import 'package:flame_audio/flame_audio.dart';

import '../utils/ttt_constants.dart';

/// Audio for Tic Tac Toe.
///
/// Uses [AudioPool] for the place sound so multiple marks can land in
/// quick succession (player → AI responds 400ms later) without waiting
/// for the previous playback.
class TttAudioService {
  TttAudioService._();
  static final TttAudioService instance = TttAudioService._();

  static const String _audioPrefix = 'assets/games/tic_tac_toe/audio/';

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _initialized = false;
  bool _bgmPlaying = false;
  bool _starting = false;

  AudioPool? _placePool;

  // ignore: unnecessary_getters_setters
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get bgmPlaying => _bgmPlaying;

  Future<void> init() async {
    if (_initialized) return;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix;
      _placePool = await FlameAudio.createPool(
        TttAudio.place,
        minPlayers: 3,
        maxPlayers: 5,
      );
    } catch (_) {
      _placePool = null; // file missing → silent play
    }
    _initialized = true;
  }

  set soundEnabled(bool value) => _soundEnabled = value;

  set musicEnabled(bool value) {
    _musicEnabled = value;
    if (!value && _bgmPlaying) stopBgm();
  }

  // ── BGM ─────────────────────────────────────────────────────

  Future<void> startBgm() async {
    if (!_musicEnabled || _bgmPlaying || _starting) return;
    _starting = true;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix;
      await FlameAudio.bgm.initialize();
      await FlameAudio.bgm.play(TttAudio.bgm, volume: 0.35);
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

  // ── SFX ─────────────────────────────────────────────────────

  Future<void> place() async {
    if (!_soundEnabled) return;
    try {
      await _placePool?.start();
    } catch (_) {}
  }

  Future<void> _playOnce(String file, {double volume = 1.0}) async {
    if (!_soundEnabled) return;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix;
      await FlameAudio.play(file, volume: volume);
    } catch (_) {}
  }

  Future<void> win()  => _playOnce(TttAudio.win, volume: 1.1);
  Future<void> lose() => _playOnce(TttAudio.lose, volume: 1.0);
}