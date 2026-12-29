import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/material.dart' show TextPainter, TextSpan, TextStyle, TextDirection;

import '../game/mmm_game.dart';
import '../utils/mmm_constants.dart';

/// One card on the board.
///
/// `isFaceUp` is the **logical** state (set immediately on tap).
/// `flipT` is the **visual** state (0 = face down, 1 = face up),
/// animated toward `isFaceUp ? 1 : 0` by [update].
class MmmCard extends PositionComponent
    with HasGameReference<MmmGame> {
  final int emojiIndex;
  final int cardIndex;

  bool isFaceUp = false;
  bool isMatched = false;
  double flipT = 0;

  static const double _flipSpeed = 4.0; // ~250ms for a full flip

  MmmCard({
    required this.emojiIndex,
    required this.cardIndex,
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
          priority: 10,
        );

  void reveal() => isFaceUp = true;
  void hide()   => isFaceUp = false;
  void markMatched() => isMatched = true;

  @override
  void update(double dt) {
    super.update(dt);
    final target = isFaceUp ? 1.0 : 0.0;
    if (flipT < target) {
      flipT = math.min(flipT + _flipSpeed * dt, target);
    } else if (flipT > target) {
      flipT = math.max(flipT - _flipSpeed * dt, target);
    }
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(size.x / 2, size.y / 2);
    // Triangle wave — 1 at flipT=0/1, 0 at flipT=0.5
    final scaleX = (flipT - 0.5).abs() * 2;
    final showFront = flipT > 0.5;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scaleX, 1);
    canvas.translate(-center.dx, -center.dy);

    if (showFront) {
      _renderFront(canvas);
    } else {
      _renderBack(canvas);
    }

    canvas.restore();
  }

  void _renderBack(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    // Fill
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      Paint()..color = MmmColors.cardBack,
    );
    // Border
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      Paint()
        ..color = MmmColors.cardBackEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Center dot
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x * 0.14,
      Paint()..color = MmmColors.cardBackEdge,
    );
  }

  void _renderFront(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);

    // Fill — white, or green-tinted when matched
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      Paint()
        ..color = isMatched
            ? Color.lerp(MmmColors.cardFront, MmmColors.cardMatched, 0.35)!
            : MmmColors.cardFront,
    );

    // Border — green ring when matched
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      Paint()
        ..color = isMatched ? MmmColors.cardMatched : MmmColors.cardFrontEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = isMatched ? 3 : 2,
    );

    // Emoji
    final tp = TextPainter(
      text: TextSpan(
        text: kMmmEmojis[emojiIndex],
        style: TextStyle(
          fontSize: size.x * 0.52,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        (size.x - tp.width) / 2,
        (size.y - tp.height) / 2,
      ),
    );
  }
}

/// The 4×4 board — owns the 16 cards and lays them out.
class MmmBoard extends PositionComponent
    with HasGameReference<MmmGame> {
  static const int gridSize = 4;

  final List<MmmCard> cards = [];
  double cellSize = 0;

  MmmBoard() : super(priority: 5, anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _layout(game.size);
    _spawnCards();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layout(size);
    _positionCards();
  }

  void _layout(Vector2 gameSize) {
    if (gameSize.x <= 0 || gameSize.y <= 0) return;
    final boardSide =
        math.min(gameSize.x, gameSize.y) * 0.85;
    cellSize = boardSide / gridSize;
    // ignore: unnecessary_this
    this.size = Vector2.all(boardSide);
    position = Vector2(
      (gameSize.x - boardSide) / 2,
      (gameSize.y - boardSide) / 2,
    );
  }

  void _spawnCards() {
    // Build 16 entries: 2 × each of 8 emoji indices.
    final pairs = <int>[];
    for (var i = 0; i < gridSize * gridSize ~/ 2; i++) {
      pairs.add(i);
      pairs.add(i);
    }
    pairs.shuffle(math.Random());

    for (var i = 0; i < pairs.length; i++) {
      final card = MmmCard(
        emojiIndex: pairs[i],
        cardIndex: i,
        position: Vector2.zero(),
        size: Vector2.zero(),
      );
      cards.add(card);
      add(card);
    }
    _positionCards();
  }

  /// Recomputes each card's on-board position and size based on the
  /// current [cellSize]. Safe to call after resize.
  void _positionCards() {
    if (cellSize == 0) return;
    final cardPadding = cellSize * 0.08;
    final cardSize = cellSize - cardPadding * 2;

    for (var i = 0; i < cards.length; i++) {
      final row = i ~/ gridSize;
      final col = i % gridSize;
      final card = cards[i];
      card.position = Vector2(
        col * cellSize + cardPadding,
        row * cellSize + cardPadding,
      );
      card.size = Vector2.all(cardSize);
    }
  }

/// Returns the card index at the given board-local coords, or -1
/// if the tap is outside the board.
int cardIndexAt(Vector2 boardLocal) {
  if (boardLocal.x < 0 || boardLocal.y < 0) return -1;
  if (boardLocal.x >= size.x || boardLocal.y >= size.y) return -1;
  final col = (boardLocal.x / cellSize).floor();
  final row = (boardLocal.y / cellSize).floor();
  if (col < 0 || col >= gridSize || row < 0 || row >= gridSize) {
    return -1;
  }
  return row * gridSize + col;
}
  void reset() {
    final pairs = <int>[];
    for (var i = 0; i < gridSize * gridSize ~/ 2; i++) {
      pairs.add(i);
      pairs.add(i);
    }
    pairs.shuffle(math.Random());

    for (var i = 0; i < cards.length; i++) {
      final c = cards[i];
      c.isFaceUp = false;
      c.isMatched = false;
      c.flipT = 0;
      // (emojiIndex is final — recreate the card if you want to re-shuffle
      // the emojis themselves. For a standard restart we only reset state.)
    }
  }

  bool get isComplete => cards.every((c) => c.isMatched);
}