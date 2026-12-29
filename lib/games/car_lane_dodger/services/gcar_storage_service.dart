import 'package:shared_preferences/shared_preferences.dart';

class GcarStorageService {
  GcarStorageService._();
  static final GcarStorageService instance = GcarStorageService._();

  SharedPreferences? _prefs;

  static const String _kHighScore    = 'gcar.high_score';
  static const String _kTotalRuns    = 'gcar.total_runs';
  static const String _kSoundEnabled = 'gcar.sound_enabled';
  static const String _kMusicEnabled = 'gcar.music_enabled';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final p = _prefs;
    if (p == null) throw StateError('GcarStorageService not initialized.');
    return p;
  }

  int get highScore => _prefs?.getInt(_kHighScore) ?? 0;

  Future<void> setHighScore(int score) async {
    if (score > highScore) await _p.setInt(_kHighScore, score);
  }

  int get totalRuns => _prefs?.getInt(_kTotalRuns) ?? 0;
  Future<void> incrementTotalRuns() =>
      _p.setInt(_kTotalRuns, totalRuns + 1);

  bool get soundEnabled => _prefs?.getBool(_kSoundEnabled) ?? true;
  Future<void> setSoundEnabled(bool v) => _p.setBool(_kSoundEnabled, v);

  bool get musicEnabled => _prefs?.getBool(_kMusicEnabled) ?? true;
  Future<void> setMusicEnabled(bool v) => _p.setBool(_kMusicEnabled, v);
}