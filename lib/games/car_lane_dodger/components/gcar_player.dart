import 'dart:ui';

import 'package:flame/components.dart';

import '../game/gcar_config.dart';
import '../game/gcar_game.dart';
import '../utils/gcar_constants.dart';

/// The player's car — bottom-center, snaps between 3 lanes.
///
/// Supports three control schemes:
///   - `moveLeft()` / `moveRight()` → tap-to-change-lane
///   - `beginDrag` / `updateDrag` / `endDrag` → drag-to-follow
class GcarPlayer extends PositionComponent with HasGameReference<GcarGame> {
  int _currentLane = 1; // middle by default
  double _targetX = 0;
  bool _isDragging = false;

  // Drag anchor — captured at drag start, used for relative movement.
  double _dragStartWorldX = 0;
  double _dragStartPlayerX = 0;

  GcarPlayer()
    : super(
        size: Vector2(GcarConfig.playerCarWidth, GcarConfig.playerCarHeight),
        anchor: Anchor.center,
        priority: 10,
      );

  int get currentLane => _currentLane;
  bool get isDragging => _isDragging;

  // Lane boundaries — computed from current game size so resize is safe.
  double get _laneWidth => game.size.x / GcarConfig.laneCount;
  double get _minX => _laneWidth * 0.5;
  double get _maxX => _laneWidth * (GcarConfig.laneCount - 0.5);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    reset();
  }

  void reset() {
    _currentLane = 1;
    _isDragging = false;
    position = Vector2(
      _laneWidth * (_currentLane + 0.5),
      game.size.y * GcarConfig.playerYRatio,
    );
    _targetX = position.x;
  }

  // ── Tap control ─────────────────────────────────────────────

  void moveLeft() {
    if (_currentLane <= 0) return;
    _currentLane--;
    _targetX = _laneWidth * (_currentLane + 0.5);
  }

  void moveRight() {
    if (_currentLane >= GcarConfig.laneCount - 1) return;
    _currentLane++;
    _targetX = _laneWidth * (_currentLane + 0.5);
  }

  // ── Drag control ────────────────────────────────────────────

  /// Called on pointer down when the gesture becomes a drag.
  /// [worldX] is the finger's starting X in game coords.
  void beginDrag(double worldX) {
    _isDragging = true;
    _dragStartWorldX = worldX;
    _dragStartPlayerX = position.x;
  }

  /// Called continuously while dragging. [worldX] is the finger's
  /// current X — car follows the **relative** movement from drag start.
  void updateDrag(double worldX) {
    if (!_isDragging) return;
    final delta = worldX - _dragStartWorldX;
    _targetX = (_dragStartPlayerX + delta).clamp(_minX, _maxX);
  }

  /// Called when the finger lifts. Snap to the nearest lane.
  void endDrag() {
    if (!_isDragging) return;
    _isDragging = false;
    final lane = ((position.x - _laneWidth * 0.5) / _laneWidth).round().clamp(
      0,
      GcarConfig.laneCount - 1,
    );
    _currentLane = lane;
    _targetX = _laneWidth * (_currentLane + 0.5);
  }

  // ── Per-frame update ────────────────────────────────────────

  @override
  void update(double dt) {
    super.update(dt);

    if (_isDragging) {
      // Direct follow — no lerp lag while the finger is down.
      position.x = _targetX;
    } else if ((position.x - _targetX).abs() > 0.5) {
      // Smooth lerp for tap moves and post-drag snap.
      final t = (dt * 12).clamp(0.0, 1.0);
      position.x += (_targetX - position.x) * t;
    } else {
      position.x = _targetX;
    }
  }

  // ── Collision ───────────────────────────────────────────────

  Rect get worldBounds => Rect.fromCenter(
    center: Offset(position.x, position.y),
    width: size.x * GcarConfig.playerHitboxScale,
    height: size.y * GcarConfig.playerHitboxScale,
  );

  // ── Render ──────────────────────────────────────────────────

  @override
  void render(Canvas canvas) {
    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-size.x / 2, -size.y / 2, size.x, size.y),
        const Radius.circular(12),
      ),
      Paint()..color = GcarColors.player,
    );

    // Windshield (front = top)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-size.x / 2 + 8, -size.y / 2 + 15, size.x - 16, 30),
        const Radius.circular(6),
      ),
      Paint()..color = GcarColors.glass,
    );

    // Headlights (front = top) — yellow glow
    final headlightPaint = Paint()..color = GcarColors.accent;
    canvas.drawCircle(
      Offset(-size.x / 2 + 12, -size.y / 2 + 10),
      3,
      headlightPaint,
    );
    canvas.drawCircle(
      Offset(size.x / 2 - 12, -size.y / 2 + 10),
      3,
      headlightPaint,
    );

// In GcarPlayer.render, after the headlight dots:
final beamPaint = Paint()
  ..color = GcarColors.accent.withValues(alpha: 0.15)
  ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

canvas.drawPath(
  Path()
    ..moveTo(-size.x / 2 + 10, -size.y / 2)
    ..lineTo(-size.x / 2 + 4, -size.y / 2 - 40)
    ..lineTo(size.x / 2 - 4, -size.y / 2 - 40)
    ..lineTo(size.x / 2 - 10, -size.y / 2)
    ..close(),
  beamPaint,
);
    // Taillights (rear = bottom) — red
    final taillightPaint = Paint()..color = GcarColors.danger;
    canvas.drawCircle(
      Offset(-size.x / 2 + 12, size.y / 2 - 10),
      3,
      taillightPaint,
    );
    canvas.drawCircle(
      Offset(size.x / 2 - 12, size.y / 2 - 10),
      3,
      taillightPaint,
    );
  }
}
