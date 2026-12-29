import 'package:shared_preferences/shared_preferences.dart';

class MmmStorageService {
  MmmStorageService._();
  static final MmmStorageService instance = MmmStorageService._();

  SharedPreferences? _prefs;

  static const String _kBestMoves  = 'mmm.best_moves';
  static const String _kGamesWon   = 'mmm.games_won';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final p = _prefs;
    if (p == null) throw StateError('MmmStorageService not initialized.');
    return p;
  }

  /// 0 = no completed game yet.
  int get bestMoves => _prefs?.getInt(_kBestMoves) ?? 0;
  int get gamesWon  => _prefs?.getInt(_kGamesWon)  ?? 0;

  /// Records a completed game. Updates bestMoves only if [moves] is
  /// fewer than the current best (or if no best is recorded).
  Future<void> recordCompletion(int moves) async {
    final currentBest = bestMoves;
    if (currentBest == 0 || moves < currentBest) {
      await _p.setInt(_kBestMoves, moves);
    }
    await _p.setInt(_kGamesWon, gamesWon + 1);
  }
}