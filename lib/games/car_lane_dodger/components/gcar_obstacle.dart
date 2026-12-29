import 'dart:ui';

import 'package:flame/components.dart';

import '../game/gcar_config.dart';
import '../game/gcar_game.dart';
import '../utils/gcar_constants.dart';

/// An oncoming car — spawns at top, moves down, collides with player.
class GcarObstacle extends PositionComponent with HasGameReference<GcarGame> {
  final int lane;
  final Color _color;
  bool _crashed = false;

  GcarObstacle({
    required this.lane,
    required Vector2 startPosition,
    Color? color,
  }) : _color = color ?? GcarColors.obstacle,
       super(
         position: startPosition,
         size: Vector2(
           GcarConfig.obstacleCarWidth,
           GcarConfig.obstacleCarHeight,
         ),
         anchor: Anchor.center,
         priority: 5,
       );

  Rect get worldBounds => Rect.fromCenter(
    center: Offset(position.x, position.y),
    width: size.x * GcarConfig.obstacleHitboxScale,
    height: size.y * GcarConfig.obstacleHitboxScale,
  );

  @override
  void update(double dt) {
    super.update(dt);

    // Use game's current speed so difficulty scaling is respected
    position.y += game.currentSpeed * dt;

    // Off the bottom
    if (position.y > game.size.y + size.y) {
      removeFromParent();
      return;
    }

    // Collision with player
    if (!_crashed && worldBounds.overlaps(game.player.worldBounds)) {
      _crashed = true;
      game.onPlayerCollision(this);
    }
  }

  @override
  void render(Canvas canvas) {
    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-size.x / 2, -size.y / 2, size.x, size.y),
        const Radius.circular(12),
      ),
      Paint()..color = _color,
    );

    // Windshield (front = bottom, since obstacle faces player)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-size.x / 2 + 8, size.y / 2 - 45, size.x - 16, 30),
        const Radius.circular(6),
      ),
      Paint()..color = GcarColors.glass,
    );

    // Headlights (front = bottom) — yellow glow, facing the player
    final headlightPaint = Paint()..color = GcarColors.accent;
    canvas.drawCircle(
      Offset(-size.x / 2 + 12, size.y / 2 - 10),
      3,
      headlightPaint,
    );
    canvas.drawCircle(
      Offset(size.x / 2 - 12, size.y / 2 - 10),
      3,
      headlightPaint,
    );

    // Taillights (rear = top) — red
    final taillightPaint = Paint()..color = GcarColors.danger;
    canvas.drawCircle(
      Offset(-size.x / 2 + 12, -size.y / 2 + 10),
      3,
      taillightPaint,
    );
    canvas.drawCircle(
      Offset(size.x / 2 - 12, -size.y / 2 + 10),
      3,
      taillightPaint,
    );
  }
}
