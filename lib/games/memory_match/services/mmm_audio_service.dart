import 'package:flame_audio/flame_audio.dart';

import '../utils/mmm_constants.dart';

/// Audio for Memory Match.
///
/// Uses [AudioPool] for `flip` — two cards can be tapped in rapid
/// succession and the flip sound must overlap. Single-shot play
/// for `match` and `win` (one at a time by design).
class MmmAudioService {
  MmmAudioService._();
  static final MmmAudioService instance = MmmAudioService._();

  static const String _audioPrefix = 'assets/games/memory_match/audio/';

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _initialized = false;
  bool _bgmPlaying = false;
  bool _starting = false;

  AudioPool? _flipPool;

  // ignore: unnecessary_getters_setters
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get bgmPlaying => _bgmPlaying;

  Future<void> init() async {
    if (_initialized) return;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix;
      _flipPool = await FlameAudio.createPool(
        MmmAudio.flip,
        minPlayers: 3,
        maxPlayers: 6,
      );
    } catch (_) {
      _flipPool = null;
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
      await FlameAudio.bgm.play(MmmAudio.bgm, volume: 0.35);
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

  Future<void> flip() async {
    if (!_soundEnabled) return;
    try {
      await _flipPool?.start();
    } catch (_) {}
  }

  Future<void> _playOnce(String file, {double volume = 1.0}) async {
    if (!_soundEnabled) return;
    try {
      FlameAudio.audioCache.prefix = _audioPrefix;
      await FlameAudio.play(file, volume: volume);
    } catch (_) {}
  }

  Future<void> match() => _playOnce(MmmAudio.match, volume: 1.1);
  Future<void> win()   => _playOnce(MmmAudio.win, volume: 1.2);
}