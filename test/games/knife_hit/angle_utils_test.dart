import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gplay/games/knife_hit/utils/angle_utils.dart';

void main() {
  group('shortestAngleDiff', () {
    test('returns 0 for identical angles', () {
      expect(shortestAngleDiff(1.5, 1.5), closeTo(0, 1e-9));
    });

    test('positive for counter-clockwise rotation', () {
      expect(shortestAngleDiff(math.pi / 2, 0), closeTo(math.pi / 2, 1e-9));
    });

    test('negative for clockwise rotation', () {
      expect(
        shortestAngleDiff(-math.pi / 2, 0),
        closeTo(-math.pi / 2, 1e-9),
      );
    });

    test('crosses the wrap-around boundary correctly', () {
      // From 6.2 (≈ -0.083) to 0.1 → shortest is ~0.183 (going through 0)
      expect(shortestAngleDiff(0.1, 6.2), closeTo(0.1831853, 1e-4));
    });

    test('always returns values in (-pi, pi]', () {
      for (var i = 0; i < 100; i++) {
        final a = (i * 0.37) - 5;
        final b = (i * 0.23) + 3;
        final diff = shortestAngleDiff(a, b);
        expect(diff, greaterThan(-math.pi - 1e-9));
        expect(diff, lessThanOrEqualTo(math.pi + 1e-9));
      }
    });
  });

  group('normalizeAngle', () {
    test('maps positive angles into [0, 2pi)', () {
      expect(normalizeAngle(0), closeTo(0, 1e-9));
      expect(normalizeAngle(math.pi), closeTo(math.pi, 1e-9));
      expect(normalizeAngle(2 * math.pi), closeTo(0, 1e-9));
      expect(normalizeAngle(3 * math.pi), closeTo(math.pi, 1e-9));
    });

    test('maps negative angles into [0, 2pi)', () {
      expect(normalizeAngle(-math.pi), closeTo(math.pi, 1e-9));
      expect(normalizeAngle(-math.pi / 2), closeTo(3 * math.pi / 2, 1e-9));
    });
  });

  group('normalizeSignedAngle', () {
    test('returns value in (-pi, pi]', () {
      expect(normalizeSignedAngle(3 * math.pi), closeTo(math.pi, 1e-9));
      expect(normalizeSignedAngle(-3 * math.pi), closeTo(-math.pi, 1e-9));
      expect(normalizeSignedAngle(math.pi / 2), closeTo(math.pi / 2, 1e-9));
    });
  });

  group('angularDistance', () {
    test('is symmetric', () {
      final d1 = angularDistance(1.0, 4.5);
      final d2 = angularDistance(4.5, 1.0);
      expect(d1, closeTo(d2, 1e-9));
    });

    test('is always non-negative', () {
      expect(angularDistance(5.0, 1.0), greaterThanOrEqualTo(0));
      expect(angularDistance(1.0, 5.0), greaterThanOrEqualTo(0));
      expect(angularDistance(0, 0), closeTo(0, 1e-9));
    });

    test('handles wrap-around', () {
      expect(angularDistance(0.1, 6.2), closeTo(0.1831853, 1e-4));
    });
  });

  group('degToRad / radToDeg', () {
    test('degToRad converts correctly', () {
      expect(degToRad(0), closeTo(0, 1e-9));
      expect(degToRad(90), closeTo(math.pi / 2, 1e-9));
      expect(degToRad(180), closeTo(math.pi, 1e-9));
      expect(degToRad(-90), closeTo(-math.pi / 2, 1e-9));
    });

    test('radToDeg converts correctly', () {
      expect(radToDeg(0), closeTo(0, 1e-9));
      expect(radToDeg(math.pi), closeTo(180, 1e-9));
      expect(radToDeg(math.pi / 2), closeTo(90, 1e-9));
    });

    test('round-trips', () {
      for (final deg in [0.0, 30.0, 45.0, 90.0, 180.0, -45.0, 360.0]) {
        expect(radToDeg(degToRad(deg)), closeTo(deg, 1e-9));
      }
    });
  });
}