import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../game/knife_hit_game.dart';
import '../utils/constants.dart';

/// A knife that is already stuck in the log.
///
/// Added as a child of [LogTarget]. Its local position and angle are
/// computed once at construction so that the knife rotates with the log
/// (parent's angle change propagates down automatically).
///
/// Design math:
///   - Tip sits at radius == logRadius (on the surface).
///   - Handle sits at radius == logRadius + knifeHeight (extending outward).
///   - Tip points radially inward toward the log center.
class Knife extends SpriteComponent with HasGameReference<KnifeHitGame> {
  final String _spritePath;

  Knife({
    required double localAngle,
    required double logRadius,
    String spritePath =
        'assets/games/knife_hit/images/knives/knife_01.png',
  // ignore: prefer_initializing_formals
  })  : _spritePath = spritePath,
        super(
          anchor: Anchor.center,
          size: Vector2(GPlaySizes.knifeWidth, GPlaySizes.knifeHeight),
          priority: 0,
        ) {
    // Parent (LogTarget) has anchor=center and size=(2R, 2R), so its
    // center lives at (R, R) in the parent's sprite-local coordinates.
    final parentCenter = Vector2(logRadius, logRadius);
    final distFromLogCenter = logRadius + size.y / 2;

    position = parentCenter +
        Vector2(
          distFromLogCenter * math.cos(localAngle),
          distFromLogCenter * math.sin(localAngle),
        );

    // Angle so the sprite's "up" (tip) points radially inward.
    angle = localAngle - math.pi / 2;
  }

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
  void render(Canvas canvas) {
    if (sprite != null) {
      super.render(canvas);
    } else {
      // Fallback: gray rectangle representing a knife.
      final paint = Paint()..color = GPlayColors.metal;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        paint,
      );
    }
  }
}