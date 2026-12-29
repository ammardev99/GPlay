import 'dart:math' as math;
import 'dart:ui';

import 'angle_utils.dart';

/// True if [point] lies inside (or on) the circle at [center] with [radius].
bool pointInCircle(Offset point, Offset center, double radius) {
  final dx = point.dx - center.dx;
  final dy = point.dy - center.dy;
  return dx * dx + dy * dy <= radius * radius;
}

/// Same as [pointInCircle] but assumes the circle is centered at the origin.
/// Useful when you've already transformed the point into the target's local space.
bool pointInCircleAtOrigin(Offset point, double radius) {
  return point.dx * point.dx + point.dy * point.dy <= radius * radius;
}

/// Angular width of a knife blade at a given radius from the log's center.
///
/// A knife of thickness `t` stuck at radius `r` occupies
/// `2 * asin(t / (2*r))` radians of the log's circumference.
/// We clamp to avoid asin domain errors when radius is tiny.
double knifeAngularWidth(double knifeThickness, double radius) {
  if (radius <= 0) return 0;
  final ratio = (knifeThickness / (2 * radius)).clamp(-1.0, 1.0);
  return 2 * math.asin(ratio);
}

/// True if a knife landing at [newAngle] would overlap any stuck knife
/// in [existingAngles], given the [angularWidth] of a knife blade.
///
/// This is the core "did I hit something?" check. Call with:
/// - newAngle      = the hit point expressed in the log's local angle
/// - existingAngles = log.stuckAngles
/// - angularWidth  = knifeAngularWidth(knifeThickness, logRadius)
bool wouldCollideWithExisting({
  required double newAngle,
  required List<double> existingAngles,
  required double angularWidth,
}) {
  for (final existing in existingAngles) {
    if (angularDistance(newAngle, existing) < angularWidth) {
      return true;
    }
  }
  return false;
}

/// Segment–circle intersection test. Returns true if the line segment
/// [lineStart] → [lineEnd] intersects the circle at [circleCenter].
///
/// Used as a coarse pre-check before doing the angular collision test —
/// cheap and eliminates the "knife hasn't reached the log yet" case.
bool lineIntersectsCircle({
  required Offset lineStart,
  required Offset lineEnd,
  required Offset circleCenter,
  required double circleRadius,
}) {
  final dx = lineEnd.dx - lineStart.dx;
  final dy = lineEnd.dy - lineStart.dy;
  final fx = lineStart.dx - circleCenter.dx;
  final fy = lineStart.dy - circleCenter.dy;

  final a = dx * dx + dy * dy;
  if (a == 0) return pointInCircle(lineStart, circleCenter, circleRadius);

  final b = 2 * (fx * dx + fy * dy);
  final c = fx * fx + fy * fy - circleRadius * circleRadius;
  final discriminant = b * b - 4 * a * c;

  if (discriminant < 0) return false;

  final t1 = (-b - math.sqrt(discriminant)) / (2 * a);
  final t2 = (-b + math.sqrt(discriminant)) / (2 * a);

  return (t1 >= 0 && t1 <= 1) || (t2 >= 0 && t2 <= 1);
}