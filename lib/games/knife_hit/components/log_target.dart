import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../game/knife_hit_game.dart';
import '../utils/angle_utils.dart';
import 'knife.dart';

/// The rotating log the player throws knives at.
class LogTarget extends SpriteComponent with HasGameReference<KnifeHitGame> {
  final double _radius;
  final String _spritePath;

  double rotationSpeed;
  final List<double> _stuckAngles = [];

  LogTarget({
    required this.rotationSpeed,
    required double radius,
    String? spritePath,
  }) : _radius = radius,
       _spritePath = spritePath ?? 'games/knife_hit/images/targets/log_01.png',
       super(
         anchor: Anchor.center,
         size: Vector2(radius * 2, radius * 2),
         priority: 1,
       );

  double get radius => _radius;

  List<double> get stuckAngles => List.unmodifiable(_stuckAngles);

  int get stuckKnifeCount => _stuckAngles.length;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Load the log sprite. Do not swallow errors:
    // SpriteComponent requires a valid sprite before mounting.
    sprite = await game.loadSprite(_spritePath);
  }

  @override
  void update(double dt) {
    super.update(dt);
    angle += rotationSpeed * dt;
  }

  // ---------------------------------------------------------------
  // Collision helpers.
  // ---------------------------------------------------------------

  Vector2 _offsetFromCenter(Vector2 local) {
    return Vector2(local.x - size.x * anchor.x, local.y - size.y * anchor.y);
  }

  /// Checks whether [worldTip] is inside the log circle.
  bool containsTip(Offset worldTip) {
    final local = toLocal(Vector2(worldTip.dx, worldTip.dy));
    return _offsetFromCenter(local).length <= _radius;
  }

  /// Returns the local angle of a world-space position.
  double localAngleOf(Offset worldTip) {
    final local = toLocal(Vector2(worldTip.dx, worldTip.dy));
    final centered = _offsetFromCenter(local);

    return math.atan2(centered.y, centered.x);
  }

  /// Checks whether a knife would overlap an existing stuck knife.
  bool wouldCollide(double localAngle, double angularWidth) {
    for (final existing in _stuckAngles) {
      if (angularDistance(localAngle, existing) < angularWidth) {
        return true;
      }
    }

    return false;
  }

  // ---------------------------------------------------------------
  // Sticking.
  // ---------------------------------------------------------------

  /// Records the angle and adds a knife to the rotating log.
  Knife stickKnife(double localAngle, {String? knifeSpritePath}) {
    _stuckAngles.add(localAngle);

    final knife = Knife(
      localAngle: localAngle,
      logRadius: _radius,
      spritePath:
          knifeSpritePath ?? 'games/knife_hit/images/knives/knife_01.png',
    );

    add(knife);

    return knife;
  }

  /// Clears stuck knives and resets rotation.
  void reset(double newRotationSpeed) {
    rotationSpeed = newRotationSpeed;
    angle = 0;

    _stuckAngles.clear();

    final stuckKnives = children.whereType<Knife>().toList();

    for (final knife in stuckKnives) {
      knife.removeFromParent();
    }
  }
}
