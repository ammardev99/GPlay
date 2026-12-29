import 'dart:async';
import 'dart:ui';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Image;

import '../components/ttt_board.dart';
import '../services/ttt_audio_service.dart';
import '../services/ttt_storage_service.dart';
import '../services/ttt_vibration_service.dart';
import '../ui/ttt_game_over_overlay.dart';
import '../ui/ttt_start_overlay.dart';
import '../utils/ttt_constants.dart';
import 'ttt_state.dart';

class TttGame extends FlameGame with TapCallbacks {
  late TttBoard board;

  TttState _state = TttState.menu;
  TttOutcome? _lastOutcome;
  bool _isProcessing = false; // blocks taps during AI move
  int _gameId = 0;            // invalidates stale async AI moves

  static const List<List<int>> _winLines = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // cols
    [0, 4, 8], [2, 4, 6],            // diagonals
  ];

  // ── Public state API ────────────────────────────────────────

  TttState get currentState => _state;
  TttOutcome? get lastOutcome => _lastOutcome;
  bool get isPlaying => _state == TttState.playing;

  @override
  Color backgroundColor() => TttColors.background;

  @override
  Future<void> onLoad() async {
    board = TttBoard();
    add(board);

    overlays.addEntry(
      'ttt_start',
      (_, game) => TttStartOverlay(game: game as TttGame),
    );
    overlays.addEntry(
      'ttt_game_over',
      (_, game) => TttGameOverOverlay(game: game as TttGame),
    );

    overlays.add('ttt_start');
  }

  // ── Tap handling ────────────────────────────────────────────

  @override
  void onTapDown(TapDownEvent event) {
    if (_state != TttState.playing) return;
    if (_isProcessing) return;

    // Convert screen tap to board-local coords
    final local = board.toLocal(event.localPosition);
    if (local.x < 0 || local.y < 0) return;
    if (local.x >= board.size.x || local.y >= board.size.y) return;

    final col = (local.x / board.cellSize).floor();
    final row = (local.y / board.cellSize).floor();
    final index = row * 3 + col;
    if (index < 0 || index >= 9) return;
    if (board.cells[index] != 0) return;

    _handlePlayerTap(index);
  }

  void _handlePlayerTap(int index) {
    _placeMark(index, 1);
    if (_checkGameEnd()) return;

    _isProcessing = true;
    _aiMove().whenComplete(() => _isProcessing = false);
  }

  // ── AI move ─────────────────────────────────────────────────

  Future<void> _aiMove() async {
    final myGameId = _gameId;
    // Small delay so the player sees their mark land before the AI answers.
    await Future.delayed(const Duration(milliseconds: 400));

    if (!isMounted) return;
    if (_state != TttState.playing) return;
    if (myGameId != _gameId) return; // game was reset → ignore stale move

    final move = _findBestMove();
    if (move == null) return;

    _placeMark(move, 2);
    _checkGameEnd();
  }

  /// AI heuristic (in priority order):
  ///   1. Win now if possible
  ///   2. Block player's winning move
  ///   3. Take center
  ///   4. Take a corner
  ///   5. Take any empty cell
  int? _findBestMove() {
    final winNow = _findWinningMove(2);
    if (winNow != null) return winNow;

    final block = _findWinningMove(1);
    if (block != null) return block;

    if (board.cells[4] == 0) return 4;

    for (final c in const [0, 2, 6, 8]) {
      if (board.cells[c] == 0) return c;
    }

    for (var i = 0; i < 9; i++) {
      if (board.cells[i] == 0) return i;
    }
    return null;
  }

  /// Returns the index that would give [player] a win, or null.
  int? _findWinningMove(int player) {
    for (var i = 0; i < 9; i++) {
      if (board.cells[i] != 0) continue;
      board.cells[i] = player;
      final won = _checkWinner() == player;
      board.cells[i] = 0;
      if (won) return i;
    }
    return null;
  }

  // ── Game helpers ────────────────────────────────────────────

  void _placeMark(int index, int player) {
    board.cells[index] = player;
    TttAudioService.instance.place();
    TttVibrationService.instance.place();
  }

  /// Returns 0 (no winner), 1 (player), or 2 (AI).
  int _checkWinner() {
    for (final line in _winLines) {
      final a = board.cells[line[0]];
      if (a != 0 && a == board.cells[line[1]] && a == board.cells[line[2]]) {
        return a;
      }
    }
    return 0;
  }

  /// Returns true if the game ended (win or draw) as a result of this check.
  bool _checkGameEnd() {
    final winner = _checkWinner();
    if (winner == 1) {
      _endGame(TttOutcome.playerWin);
      return true;
    }
    if (winner == 2) {
      _endGame(TttOutcome.aiWin);
      return true;
    }
    if (board.cells.every((c) => c != 0)) {
      _endGame(TttOutcome.draw);
      return true;
    }
    return false;
  }

  void _endGame(TttOutcome outcome) {
    _state = TttState.gameOver;
    _lastOutcome = outcome;

    switch (outcome) {
      case TttOutcome.playerWin:
        TttAudioService.instance.win();
        TttVibrationService.instance.win();
      case TttOutcome.aiWin:
        TttAudioService.instance.lose();
        TttVibrationService.instance.lose();
      case TttOutcome.draw:
        // No sound — neutral outcome.
        break;
    }

    TttAudioService.instance.stopBgm();
    TttStorageService.instance.recordGame(outcome);
    overlays.add('ttt_game_over');
  }

  // ── UI actions ──────────────────────────────────────────────

  void startGame() {
    overlays.remove('ttt_start');
    _reset();
    _state = TttState.playing;
    TttAudioService.instance.startBgm();
  }

  void restartGame() {
    overlays.remove('ttt_game_over');
    _reset();
    _state = TttState.playing;
    TttAudioService.instance.startBgm();
  }

  void _reset() {
    _gameId++;
    _isProcessing = false;
    _lastOutcome = null;
    board.reset();
  }
}