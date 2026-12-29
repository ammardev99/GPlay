import 'dart:ui';

import 'package:flame/components.dart';

import '../game/knife_hit_game.dart';
import '../utils/constants.dart';

/// A knife currently flying toward the log.
///
/// Uses `Anchor.bottomCenter` so `position` is the handle — the visual
/// bottom of the knife. The tip is at `position - (0, size.y)`.
class ThrowableKnife extends SpriteComponent
    with HasGameReference<KnifeHitGame> {
  final double speed;
  final String _spritePath;
  bool _resolved = false;

  ThrowableKnife({
    required Vector2 startPosition,
    this.speed = 900,
    String spritePath =
        'assets/games/knife_hit/images/knives/knife_01.png',
  // ignore: prefer_initializing_formals
  })  : _spritePath = spritePath,
        super(
          position: startPosition.clone(),
          size: Vector2(GPlaySizes.knifeWidth, GPlaySizes.knifeHeight),
          anchor: Anchor.bottomCenter,
          priority: 10,
        );

  /// World position of the blade's tip (top-center of the sprite).
  Offset get tipPosition =>
      Offset(position.x, position.y - size.y);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    try {
      sprite = await game.loadSprite(_spritePath);
    } catch (_) {
      sprite = null;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_resolved) return;

    // Move upward (screen coordinates: y decreases going up).
    position.y -= speed * dt;

    // Hit test: tip entering the log's circle.
    final tip = tipPosition;
    if (game.logTarget.containsTip(tip)) {
      _resolved = true;
      game.onThrowableKnifeReachedLog(this, tip);
      return;
    }

    // Safety: remove if we somehow flew past the log.
    if (position.y < -size.y) {
      _resolved = true;
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (sprite != null) {
      super.render(canvas);
    } else {
      final paint = Paint()..color = GPlayColors.metal;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        paint,
      );
    }
  }
}