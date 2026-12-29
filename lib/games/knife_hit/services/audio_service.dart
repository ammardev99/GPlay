// ignore_for_file: avoid_print

import 'package:flame_audio/flame_audio.dart';

import '../utils/constants.dart';

/// Wraps FlameAudio so the rest of the game doesn't care about missing
/// files, muted settings, or platform quirks.
///
/// NOTE: Setting [musicEnabled] does NOT auto-play BGM. Call [startBgm]
/// explicitly when the game begins. This prevents the shell (grid screen)
/// from playing music at app boot.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  static const String _audioPrefix = 'assets/games/knife_hit/audio/';

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _initialized = false;
  bool _bgmPlaying = false;
  bool _starting = false; // guards against concurrent startBgm() calls

  // ignore: unnecessary_getters_setters
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get bgmPlaying => _bgmPlaying;

  Future<void> init() async {
    if (_initialized) return;
    FlameAudio.audioCache.prefix = _audioPrefix;
    _initialized = true;
  }

  // ── Preferences ─────────────────────────────────────────────
  // Setting these NEVER starts BGM. Use startBgm() explicitly.

  set soundEnabled(bool value) {
    _soundEnabled = value;
  }

  set musicEnabled(bool value) {
    _musicEnabled = value;
    if (!value && _bgmPlaying) {
      stopBgm();
    }
  }

  // ── BGM ─────────────────────────────────────────────────────

  Future<void> startBgm() async {
    print(
      '[AudioService] startBgm() called — musicEnabled=$_musicEnabled, bgmPlaying=$_bgmPlaying',
    );
    if (!_musicEnabled) return;
    if (_bgmPlaying || _starting) return;
    _starting = true;
    try {
      await FlameAudio.bgm.initialize();
      await FlameAudio.bgm.play(GPlayAudio.bgm, volume: 0.4);
      _bgmPlaying = true;
      print('[AudioService] BGM started');
    } catch (e) {
      print('[AudioService] startBgm failed: $e');
      _bgmPlaying = false;
    } finally {
      _starting = false;
    }
  }

  Future<void> stopBgm() async {
    print('[AudioService] stopBgm() called — bgmPlaying=$_bgmPlaying');
    if (!_bgmPlaying) return;
    try {
      await FlameAudio.bgm.stop();
    } catch (_) {}
    _bgmPlaying = false;
    print('[AudioService] BGM stopped');
  }

  Future<void> pauseBgm() async {
    if (!_bgmPlaying) return;
    try {
      await FlameAudio.bgm.pause();
    } catch (_) {}
  }

  Future<void> resumeBgm() async {
    if (!_musicEnabled) return;
    if (!_bgmPlaying) return;
    try {
      await FlameAudio.bgm.resume();
    } catch (_) {}
  }

  // ── SFX ─────────────────────────────────────────────────────

  Future<void> _playSfx(String file, {double volume = 1.0}) async {
    if (!_soundEnabled) return;
    try {
      await FlameAudio.play(file, volume: volume);
    } catch (_) {
      // Missing file, codec issue, etc. — never crash a game over sound.
    }
  }

  Future<void> throwKnife() => _playSfx(GPlayAudio.throwSfx);
  Future<void> stickKnife() => _playSfx(GPlayAudio.stickSfx);
  Future<void> fail() => _playSfx(GPlayAudio.failSfx);
  Future<void> levelComplete() => _playSfx(GPlayAudio.stickSfx, volume: 1.2);
}
