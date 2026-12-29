import 'package:shared_preferences/shared_preferences.dart';

/// Persistent storage for Knife Hit progress and preferences.
///
/// Safe to read before [init] — returns defaults. Writes before [init]
/// will throw a descriptive error so you catch setup bugs early.
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  SharedPreferences? _prefs;

  static const String _kHighScore      = 'knife_hit.high_score';
  static const String _kUnlockedLevel  = 'knife_hit.unlocked_level';
  static const String _kSoundEnabled   = 'knife_hit.sound_enabled';
  static const String _kMusicEnabled   = 'knife_hit.music_enabled';
  static const String _kTotalThrows    = 'knife_hit.total_throws';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError(
        'StorageService not initialized. Call StorageService.instance.init() '
        'during app startup.',
      );
    }
    return prefs;
  }

  // -------------------- High score --------------------

  int get highScore => _prefs?.getInt(_kHighScore) ?? 0;

  Future<void> setHighScore(int score) async {
    if (score > highScore) await _p.setInt(_kHighScore, score);
  }

  // -------------------- Level progression --------------------

  int get unlockedLevel => _prefs?.getInt(_kUnlockedLevel) ?? 1;

  Future<void> setUnlockedLevel(int level) async {
    if (level > unlockedLevel) await _p.setInt(_kUnlockedLevel, level);
  }

  // -------------------- Preferences --------------------

  bool get soundEnabled => _prefs?.getBool(_kSoundEnabled) ?? true;
  Future<void> setSoundEnabled(bool value) => _p.setBool(_kSoundEnabled, value);

  bool get musicEnabled => _prefs?.getBool(_kMusicEnabled) ?? true;
  Future<void> setMusicEnabled(bool value) => _p.setBool(_kMusicEnabled, value);

  // -------------------- Stats (optional telemetry) --------------------

  int get totalThrows => _prefs?.getInt(_kTotalThrows) ?? 0;
  Future<void> incrementTotalThrows() async =>
      _p.setInt(_kTotalThrows, totalThrows + 1);

  // -------------------- Reset --------------------

  Future<void> resetProgress() async {
    await _p.remove(_kHighScore);
    await _p.remove(_kUnlockedLevel);
    await _p.remove(_kTotalThrows);
  }
}