import 'dart:ui';

import 'package:flame/components.dart';

import '../../utils/gcar_constants.dart';

class GcarCrashParticle extends PositionComponent {
  final Vector2 velocity;
  final double lifetime;
  final double particleRadius;
  final Color _color;
  double _elapsed = 0;

  late final Paint _paint;

  GcarCrashParticle({
    required Vector2 position,
    required Vector2 velocity,
    this.lifetime = 0.7,
    this.particleRadius = 4.0,
    Color? color,
  })  : velocity = velocity.clone(),
        _color = color ?? GcarColors.accent,
        super(position: position.clone(), priority: 20) {
    _paint = Paint()..color = _color;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position += velocity * dt;
    velocity.y += 400 * dt;

    if (_elapsed >= lifetime) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final progress = (_elapsed / lifetime).clamp(0.0, 1.0);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    _paint.color = _color.withValues(alpha: alpha);
    canvas.drawCircle(
      Offset.zero,
      particleRadius * (1 - progress * 0.5),
      _paint,
    );
  }
}