import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../game/ttt_game.dart';
import '../utils/ttt_constants.dart';

/// The 3×3 board — owns the cell state and renders grid + marks.
///
/// `cells` layout matches standard Tic Tac Toe reading order:
///   0 1 2
///   3 4 5
///   6 7 8
///
/// Values: 0 = empty, 1 = player (X), 2 = AI (O).
class TttBoard extends PositionComponent with HasGameReference<TttGame> {
  final List<int> cells = List.filled(9, 0);
  double cellSize = 0;

  TttBoard()
      : super(
          priority: 5,
          anchor: Anchor.topLeft,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _layout(game.size);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layout(size);
  }

  /// Sizes and centers the board based on the game area.
  /// Board = square, 85% of the smaller screen dimension.
  void _layout(Vector2 gameSize) {
    if (gameSize.x <= 0 || gameSize.y <= 0) return;
    final boardSide = math.min(gameSize.x, gameSize.y) * 0.85;
    cellSize = boardSide / 3;
    size = Vector2.all(boardSide);
    position = Vector2(
      (gameSize.x - boardSide) / 2,
      (gameSize.y - boardSide) / 2,
    );
  }

  /// Local-space center of the given cell. Used both for rendering marks
  /// and for verifying tap hit-testing.
  Offset cellCenter(int index) {
    final row = index ~/ 3;
    final col = index % 3;
    return Offset((col + 0.5) * cellSize, (row + 0.5) * cellSize);
  }

  /// Clears all marks. Called on restart.
  void reset() {
    for (var i = 0; i < 9; i++) {
      cells[i] = 0;
    }
  }

  // ── Rendering ───────────────────────────────────────────────

  @override
  void render(Canvas canvas) {
    // Board background
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(16),
      ),
      Paint()..color = TttColors.boardBg,
    );

    // Grid lines (2 vertical, 2 horizontal)
    final linePaint = Paint()
      ..color = TttColors.gridLine
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final inset = cellSize * 0.12;
    for (var i = 1; i < 3; i++) {
      final x = i * cellSize;
      canvas.drawLine(
        Offset(x, inset),
        Offset(x, size.y - inset),
        linePaint,
      );
      final y = i * cellSize;
      canvas.drawLine(
        Offset(inset, y),
        Offset(size.x - inset, y),
        linePaint,
      );
    }

    // Marks
    for (var i = 0; i < 9; i++) {
      final v = cells[i];
      if (v == 0) continue;
      final c = cellCenter(i);
      if (v == 1) {
        _drawX(canvas, c);
      } else {
        _drawO(canvas, c);
      }
    }
  }

  void _drawX(Canvas canvas, Offset center) {
    final s = cellSize * 0.28;
    final paint = Paint()
      ..color = TttColors.xColor
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      center + Offset(-s, -s),
      center + Offset(s, s),
      paint,
    );
    canvas.drawLine(
      center + Offset(s, -s),
      center + Offset(-s, s),
      paint,
    );
  }

  void _drawO(Canvas canvas, Offset center) {
    final radius = cellSize * 0.29;
    final paint = Paint()
      ..color = TttColors.oColor
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, paint);
  }
}