import 'package:shared_preferences/shared_preferences.dart';

class G248StorageService {
  G248StorageService._();
  static final G248StorageService instance = G248StorageService._();

  SharedPreferences? _prefs;

  static const String _kBestScore = 'g248.best_score';
  static const String _kGamesPlayed = 'g248.games_played';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final p = _prefs;
    if (p == null) throw StateError('G248StorageService not initialized.');
    return p;
  }

  int get bestScore   => _prefs?.getInt(_kBestScore) ?? 0;
  int get gamesPlayed => _prefs?.getInt(_kGamesPlayed) ?? 0;

  Future<void> setBestScore(int score) async {
    if (score > bestScore) await _p.setInt(_kBestScore, score);
  }

  Future<void> incrementGamesPlayed() =>
      _p.setInt(_kGamesPlayed, gamesPlayed + 1);
}