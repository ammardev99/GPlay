import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Image;

import '../components/g248_board.dart';
import '../services/g248_audio_service.dart';
import '../services/g248_storage_service.dart';
import '../ui/g248_game_over_overlay.dart';
import '../ui/g248_start_overlay.dart';
import '../utils/g248_constants.dart';

enum G248State { menu, playing, gameOver }

class G248Game extends FlameGame with DragCallbacks {
  late G248Board board;

  G248State _state = G248State.menu;
  int _score = 0;
  int _bestScore = 0;

  // Swipe tracking
  double _dragStartX = 0;
  double _dragStartY = 0;
  bool _dragCaptured = false;
  static const double _swipeThreshold = 30.0;

  // ── Public state API ────────────────────────────────────────

  G248State get currentState => _state;
  bool get isPlaying => _state == G248State.playing;
  int get score => _score;
  int get bestScore => _bestScore;

  @override
  Color backgroundColor() => G248Colors.background;

  @override
  Future<void> onLoad() async {
    _bestScore = G248StorageService.instance.bestScore;

    board = G248Board();
    add(board);

    overlays.addEntry(
      'g248_start',
      (_, game) => G248StartOverlay(game: game as G248Game),
    );
    overlays.addEntry(
      'g248_game_over',
      (_, game) => G248GameOverOverlay(game: game as G248Game),
    );

    overlays.add('g248_start');
  }

  // ── Drag gestures ───────────────────────────────────────────

  @override
  // ignore: must_call_super
  void onDragStart(DragStartEvent event) {
    if (!isPlaying) return;
    _dragStartX = event.localPosition.x;
    _dragStartY = event.localPosition.y;
    _dragCaptured = false;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (!isPlaying) return;
    if (_dragCaptured) return;

    final dx = event.localEndPosition.x - _dragStartX;
    final dy = event.localEndPosition.y - _dragStartY;

    if (dx.abs() < _swipeThreshold && dy.abs() < _swipeThreshold) return;

    _dragCaptured = true;

    if (dx.abs() > dy.abs()) {
      board.move(dx > 0 ? G248Direction.right : G248Direction.left);
    } else {
      board.move(dy > 0 ? G248Direction.down : G248Direction.up);
    }
  }

  // ── Board callbacks ─────────────────────────────────────────

  void addScore(int points) {
    _score += points;
    if (_score > _bestScore) {
      _bestScore = _score;
    }
  }

  void onSlideSfx() => G248AudioService.instance.slide();
  void onMergeSfx() => G248AudioService.instance.merge();

  void onGameOver() {
    _state = G248State.gameOver;
    G248AudioService.instance.lose();
    G248AudioService.instance.stopBgm();
    G248StorageService.instance.setBestScore(_bestScore);
    overlays.add('g248_game_over');
  }

  // ── UI actions ──────────────────────────────────────────────

  void startGame() {
    overlays.remove('g248_start');
    _reset();
    _state = G248State.playing;
    G248AudioService.instance.startBgm();
  }

  void restartGame() {
    overlays.remove('g248_game_over');
    _reset();
    _state = G248State.playing;
    G248AudioService.instance.startBgm();
  }

  void _reset() {
    _score = 0;
    _dragCaptured = false;
    board.reset();
  }

  // ── Score HUD ───────────────────────────────────────────────

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    _paintStat(canvas, 'SCORE', '$_score', const Offset(24, 20));
    _paintStat(
      canvas,
      'BEST',
      '$_bestScore',
      Offset(size.x - 24, 20),
      alignRight: true,
    );
  }

  void _paintStat(
    Canvas canvas,
    String label,
    String value,
    Offset anchor, {
    bool alignRight = false,
  }) {
    final labelTp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: G248Colors.textMuted,
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final valueTp = TextPainter(
      text: TextSpan(
        text: value,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: G248Colors.text,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    if (alignRight) {
      labelTp.paint(
        canvas,
        Offset(anchor.dx - labelTp.width, anchor.dy),
      );
      valueTp.paint(
        canvas,
        Offset(anchor.dx - valueTp.width, anchor.dy + 16),
      );
    } else {
      labelTp.paint(canvas, anchor);
      valueTp.paint(canvas, Offset(anchor.dx, anchor.dy + 16));
    }
  }
}