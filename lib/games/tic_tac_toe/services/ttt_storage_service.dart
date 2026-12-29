import 'package:shared_preferences/shared_preferences.dart';

import '../game/ttt_state.dart';

class TttStorageService {
  TttStorageService._();
  static final TttStorageService instance = TttStorageService._();

  SharedPreferences? _prefs;

  static const String _kWins   = 'ttt.wins';
  static const String _kLosses = 'ttt.losses';
  static const String _kDraws  = 'ttt.draws';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final p = _prefs;
    if (p == null) throw StateError('TttStorageService not initialized.');
    return p;
  }

  int get wins   => _prefs?.getInt(_kWins)   ?? 0;
  int get losses => _prefs?.getInt(_kLosses) ?? 0;
  int get draws  => _prefs?.getInt(_kDraws)  ?? 0;

  Future<void> recordGame(TttOutcome outcome) async {
    switch (outcome) {
      case TttOutcome.playerWin:
        await _p.setInt(_kWins, wins + 1);
      case TttOutcome.aiWin:
        await _p.setInt(_kLosses, losses + 1);
      case TttOutcome.draw:
        await _p.setInt(_kDraws, draws + 1);
    }
  }
}