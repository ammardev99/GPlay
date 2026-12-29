import 'dart:ui';

import 'package:flame/components.dart';

import '../game/gcar_config.dart';
import '../game/gcar_game.dart';
import '../game/gcar_state.dart';
import '../utils/gcar_constants.dart';

/// Full-screen road: background, dashed lane dividers, side barriers.
class GcarRoad extends PositionComponent with HasGameReference<GcarGame> {
  final double _stripeHeight = 60;
  final double _stripeGap = 60;
  double _stripeOffset = 0;

  GcarRoad() : super(priority: 0);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
    position = Vector2.zero();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.currentState != GcarState.playing) return;
    _stripeOffset =
        (_stripeOffset + game.currentSpeed * dt) % (_stripeHeight + _stripeGap);
  }

  @override
  void render(Canvas canvas) {
    // Road surface
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = GcarColors.road,
    );

    // Lane dividers
    final stripePaint = Paint()..color = GcarColors.laneStripe;
    final laneWidth = size.x / GcarConfig.laneCount;

    for (var i = 1; i < GcarConfig.laneCount; i++) {
      final x = laneWidth * i - 2;
      var y = -(_stripeHeight + _stripeGap) + _stripeOffset;
      while (y < size.y) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, 4, _stripeHeight),
          stripePaint,
        );
        y += _stripeHeight + _stripeGap;
      }
    }

    // Side barriers
    final barrierPaint = Paint()..color = GcarColors.barrier;
    canvas.drawRect(Rect.fromLTWH(0, 0, 4, size.y), barrierPaint);
    canvas.drawRect(Rect.fromLTWH(size.x - 4, 0, 4, size.y), barrierPaint);
  }
}