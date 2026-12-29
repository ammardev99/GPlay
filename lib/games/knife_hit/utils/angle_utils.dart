import 'dart:math' as math;

/// Returns the shortest signed angular difference from `b` to `a`,
/// in the range (-pi, pi]. Positive = counter-clockwise.
///
/// This is THE function that makes rotating-target collision work.
/// Example: a=0.1, b=6.2 → returns ~0.183 (going the short way), not -6.1.
double shortestAngleDiff(double a, double b) {
  const twoPi = 2 * math.pi;
  var diff = (a - b) % twoPi;
  if (diff > math.pi) diff -= twoPi;
  if (diff < -math.pi) diff += twoPi;
  return diff;
}

/// Normalize any angle into [0, 2*pi).
double normalizeAngle(double angle) {
  const twoPi = 2 * math.pi;
  var result = angle % twoPi;
  if (result < 0) result += twoPi;
  return result;
}

/// Normalize any angle into (-pi, pi].
double normalizeSignedAngle(double angle) => shortestAngleDiff(angle, 0);

/// Angular distance between two angles — always non-negative, in [0, pi].
double angularDistance(double a, double b) => shortestAngleDiff(a, b).abs();

/// Degrees → radians.
double degToRad(double degrees) => degrees * math.pi / 180.0;

/// Radians → degrees.
double radToDeg(double radians) => radians * 180.0 / math.pi;