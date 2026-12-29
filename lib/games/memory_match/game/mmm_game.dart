import 'dart:async';
import 'dart:ui';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Image;

import '../components/mmm_board.dart';
import '../services/mmm_audio_service.dart';
import '../services/mmm_storage_service.dart';
import '../services/mmm_vibration_service.dart';
import '../ui/mmm_game_over_overlay.dart';
import '../ui/mmm_start_overlay.dart';
import '../utils/mmm_constants.dart';
import 'mmm_state.dart';

class MmmGame extends FlameGame with TapCallbacks {
  late MmmBoard board;

  MmmState _state = MmmState.menu;
  int _moves = 0;
  int? _firstIndex;
  int? _secondIndex;
  bool _inputLocked = false;
  int _gameId = 0; // guards stale async work across restarts

  // ── Public state API ────────────────────────────────────────

  MmmState get currentState => _state;
  bool get isPlaying => _state == MmmState.playing;
  int get moves => _moves;

  @override
  Color backgroundColor() => MmmColors.background;

  @override
  Future<void> onLoad() async {
    board = MmmBoard();
    add(board);

    overlays.addEntry(
      'mmm_start',
      (_, game) => MmmStartOverlay(game: game as MmmGame),
    );
    overlays.addEntry(
      'mmm_game_over',
      (_, game) => MmmGameOverOverlay(game: game as MmmGame),
    );

    overlays.add('mmm_start');
  }

  // ── Tap handling ────────────────────────────────────────────

  @override
  void onTapDown(TapDownEvent event) {
    if (_state != MmmState.playing) return;
    if (_inputLocked) return;

    final local = board.toLocal(event.localPosition);
    final index = board.cardIndexAt(local);
    if (index < 0) return;

    final card = board.cards[index];
    if (card.isMatched) return;
    if (card.isFaceUp) return;

    _handleCardTap(index);
  }

  void _handleCardTap(int index) {
    board.cards[index].reveal();
    MmmAudioService.instance.flip();
    MmmVibrationService.instance.flip();

    if (_firstIndex == null) {
      _firstIndex = index;
      // No lock yet — user can tap a second card immediately.
      return;
    }

    // Second tap
    _secondIndex = index;
    _inputLocked = true;
    _moves++;
    _resolveMatch();
  }

  Future<void> _resolveMatch() async {
    final myGameId = _gameId;
    final firstIdx = _firstIndex!;
    final secondIdx = _secondIndex!;

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isMounted) return; // ← was: if (!mounted) return;
    if (_gameId != myGameId) return;

    final a = board.cards[firstIdx];
    final b = board.cards[secondIdx];

    if (a.emojiIndex == b.emojiIndex) {
      // Match
      a.markMatched();
      b.markMatched();
      MmmAudioService.instance.match();
      MmmVibrationService.instance.match();

      _firstIndex = null;
      _secondIndex = null;
      _inputLocked = false;

      if (board.isComplete) {
        _finishGame();
      }
      return;
    }

    // No match — hold visible for 700ms, then flip back
    await Future.delayed(const Duration(milliseconds: 700));
    if (!isMounted) return; // ← was: if (!mounted) return;
    if (_gameId != myGameId) return;

    a.hide();
    b.hide();

    // Wait for flip-down animations
    await Future.delayed(const Duration(milliseconds: 300));
    if (!isMounted) return; // ← was: if (!mounted) return;
    if (_gameId != myGameId) return;

    _firstIndex = null;
    _secondIndex = null;
    _inputLocked = false;
  }

  // ── End of game ─────────────────────────────────────────────

  void _finishGame() {
    _state = MmmState.gameOver;
    _inputLocked = true;
    MmmAudioService.instance.win();
    MmmVibrationService.instance.win();
    MmmAudioService.instance.stopBgm();
    MmmStorageService.instance.recordCompletion(_moves);
    overlays.add('mmm_game_over');
  }

  // ── UI actions ──────────────────────────────────────────────

  void startGame() {
    overlays.remove('mmm_start');
    _reset();
    _state = MmmState.playing;
    MmmAudioService.instance.startBgm();
  }

  void restartGame() {
    overlays.remove('mmm_game_over');
    _reset();
    _state = MmmState.playing;
    MmmAudioService.instance.startBgm();
  }

  void _reset() {
    _gameId++;
    _moves = 0;
    _firstIndex = null;
    _secondIndex = null;
    _inputLocked = false;
    board.reset();
  }
}
