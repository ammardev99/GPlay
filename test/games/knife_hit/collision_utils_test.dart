import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gplay/games/knife_hit/utils/collision_utils.dart';

void main() {
  group('pointInCircle', () {
    test('center is inside', () {
      expect(
        pointInCircle(const Offset(50, 50), const Offset(50, 50), 10),
        isTrue,
      );
    });

    test('point exactly on boundary counts as inside', () {
      expect(
        pointInCircle(const Offset(60, 50), const Offset(50, 50), 10),
        isTrue,
      );
    });

    test('point just outside is rejected', () {
      expect(
        pointInCircle(const Offset(60.1, 50), const Offset(50, 50), 10),
        isFalse,
      );
    });

    test('diagonal distance (3-4-5 triangle)', () {
      expect(pointInCircle(const Offset(3, 4), Offset.zero, 5), isTrue);
      expect(pointInCircle(const Offset(3, 4), Offset.zero, 4.9), isFalse);
    });
  });

  group('pointInCircleAtOrigin', () {
    test('origin is inside any positive radius', () {
      expect(pointInCircleAtOrigin(Offset.zero, 1), isTrue);
    });

    test('boundary check', () {
      expect(pointInCircleAtOrigin(const Offset(5, 0), 5), isTrue);
      expect(pointInCircleAtOrigin(const Offset(5, 0), 4.99), isFalse);
    });

    test('zero radius only includes origin', () {
      expect(pointInCircleAtOrigin(Offset.zero, 0), isTrue);
      expect(pointInCircleAtOrigin(const Offset(1, 0), 0), isFalse);
    });
  });

  group('knifeAngularWidth', () {
    test('returns 0 for zero or negative radius', () {
      expect(knifeAngularWidth(8, 0), 0);
      expect(knifeAngularWidth(8, -5), 0);
    });

    test('scales inversely with radius', () {
      final width100 = knifeAngularWidth(8, 100);
      final width200 = knifeAngularWidth(8, 200);
      expect(width200, lessThan(width100));
    });

    test('approximates thickness / radius for small angles', () {
      // For small angles, 2 * asin(t / (2r)) ≈ t / r
      final t = 8.0;
      final r = 100.0;
      final width = knifeAngularWidth(t, r);
      expect(width, closeTo(t / r, 0.005));
    });

    test('clamps to avoid asin domain errors', () {
      // thickness much larger than radius — should not throw
      final width = knifeAngularWidth(1000, 10);
      expect(width, lessThanOrEqualTo(math.pi));
      expect(width, greaterThan(0));
    });
  });

  group('wouldCollideWithExisting', () {
    test('empty existing list never collides', () {
      expect(
        wouldCollideWithExisting(
          newAngle: 1.0,
          existingAngles: const [],
          angularWidth: 0.1,
        ),
        isFalse,
      );
    });

    test('collides when within angular width', () {
      expect(
        wouldCollideWithExisting(
          newAngle: 1.0,
          existingAngles: const [1.05],
          angularWidth: 0.1,
        ),
        isTrue,
      );
    });

    test('no collision when clearly separated', () {
      expect(
        wouldCollideWithExisting(
          newAngle: 1.0,
          existingAngles: const [2.0],
          angularWidth: 0.1,
        ),
        isFalse,
      );
    });

    test('handles wrap-around across 0/2pi', () {
      // 0.05 and 6.25 are close (0.083 apart the short way)
      expect(
        wouldCollideWithExisting(
          newAngle: 0.05,
          existingAngles: const [6.25],
          angularWidth: 0.1,
        ),
        isTrue,
      );
    });

    test('boundary — exactly at angular width does NOT collide', () {
      // angularDistance = 0.1, angularWidth = 0.1 → not < 0.1 → false
      expect(
        wouldCollideWithExisting(
          newAngle: 0.1,
          existingAngles: const [0.0],
          angularWidth: 0.1,
        ),
        isFalse,
      );
    });

    test('collides with any of multiple existing knives', () {
      expect(
        wouldCollideWithExisting(
          newAngle: 2.0,
          existingAngles: const [0.5, 1.0, 2.05, 4.0],
          angularWidth: 0.1,
        ),
        isTrue,
      );
    });
  });

  group('lineIntersectsCircle', () {
    test('line through circle center intersects', () {
      expect(
        lineIntersectsCircle(
          lineStart: const Offset(0, 50),
          lineEnd: const Offset(100, 50),
          circleCenter: const Offset(50, 50),
          circleRadius: 10,
        ),
        isTrue,
      );
    });

    test('line missing circle does not intersect', () {
      expect(
        lineIntersectsCircle(
          lineStart: const Offset(0, 20),
          lineEnd: const Offset(100, 20),
          circleCenter: const Offset(50, 50),
          circleRadius: 10,
        ),
        isFalse,
      );
    });

    test('segment ending before circle does not intersect', () {
      expect(
        lineIntersectsCircle(
          lineStart: const Offset(0, 50),
          lineEnd: const Offset(30, 50),
          circleCenter: const Offset(50, 50),
          circleRadius: 10,
        ),
        isFalse,
      );
    });

    test('segment starting after circle does not intersect', () {
      expect(
        lineIntersectsCircle(
          lineStart: const Offset(70, 50),
          lineEnd: const Offset(100, 50),
          circleCenter: const Offset(50, 50),
          circleRadius: 10,
        ),
        isFalse,
      );
    });

    test('tangent line touches the circle', () {
      // y = 0 line, circle at (0, -5) with radius 5 → tangent at (0, 0)
      expect(
        lineIntersectsCircle(
          lineStart: const Offset(-10, 0),
          lineEnd: const Offset(10, 0),
          circleCenter: const Offset(0, -5),
          circleRadius: 5,
        ),
        isTrue,
      );
    });

    test('zero-length segment reduces to point-in-circle', () {
      expect(
        lineIntersectsCircle(
          lineStart: const Offset(50, 50),
          lineEnd: const Offset(50, 50),
          circleCenter: const Offset(50, 50),
          circleRadius: 10,
        ),
        isTrue,
      );
    });
  });
}