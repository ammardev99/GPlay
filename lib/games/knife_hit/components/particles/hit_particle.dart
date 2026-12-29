import 'dart:ui';

import 'package:flame/components.dart';

/// Short-lived spark that flies off the log on impact.
///
/// No size/anchor → `Offset.zero` in `render` is the component's `position`
/// in world space, so we draw directly there.
class HitParticle extends PositionComponent {
  final Vector2 velocity;
  final double lifetime;
  final double radius;
  double _elapsed = 0;

  late final Paint _paint;

  HitParticle({
    required Vector2 position,
    required Vector2 velocity,
    required Color color,
    this.lifetime = 0.6,
    this.radius = 3.0,
  })  : velocity = velocity.clone(),
        super(position: position.clone(), priority: 20) {
    _paint = Paint()..color = color;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    position += velocity * dt;
    velocity.y += 500 * dt; // gravity

    if (_elapsed >= lifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final progress = (_elapsed / lifetime).clamp(0.0, 1.0);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);

    _paint.color = _paint.color.withValues(alpha: alpha);
    canvas.drawCircle(
      Offset.zero,
      radius * (1 - progress * 0.5),
      _paint,
    );
  }
}