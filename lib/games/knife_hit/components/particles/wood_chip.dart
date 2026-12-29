import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../utils/constants.dart';

class WoodChip extends PositionComponent {
  final Vector2 velocity;
  final double lifetime;
  final double chipSize;
  final double _spinSpeed;
  double _elapsed = 0;

  late final Paint _paint;

  WoodChip({
    required Vector2 position,
    required Vector2 velocity,
    this.lifetime = 0.8,
    this.chipSize = 5.0,
    Color? color,
    double? spinSpeed,
  }) : velocity = velocity.clone(),
       _spinSpeed = spinSpeed ?? (math.Random().nextDouble() - 0.5) * 8.0,
       super(position: position.clone(), priority: 20) {
    _paint = Paint()..color = color ?? GPlayColors.wood;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    position += velocity * dt;
    velocity.y += 600 * dt;
    angle += _spinSpeed * dt;

    if (_elapsed >= lifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final progress = (_elapsed / lifetime).clamp(0.0, 1.0);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);

    _paint.color = _paint.color.withValues(alpha: alpha);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset.zero,
        width: chipSize,
        height: chipSize * 0.7,
      ),
      _paint,
    );
  }
}
