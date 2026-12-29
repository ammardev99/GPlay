import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/material.dart'
    show FontWeight, TextDirection, TextPainter, TextSpan, TextStyle;

import '../utils/g248_constants.dart';

/// One tile on the 2048 board.
class G248Tile extends PositionComponent {
  int value;

  // Slide animation
  Vector2 _fromPos;
  Vector2 _toPos;
  double _slideProgress = 1.0;
  bool isSliding = false;

  // Spawn (scale-in) animation
  double _spawnProgress = 1.0;
  bool isSpawning = false;

  // Merge (pulse) animation
  double _mergeProgress = 1.0;
  bool isMerging = false;
  double _visualScale = 1.0;

  // Value to apply when the current slide ends (set on merge survivors)
  int? _pendingValue;

  // True if this tile will be removed after the slide (merge absorbed)
  bool isAbsorbed = false;

  G248Tile({
    required this.value,
    required Vector2 position,
    required Vector2 size,
  }) : _fromPos = position.clone(),
       _toPos = position.clone(),
       super(
         position: position.clone(),
         size: size,
         anchor: Anchor.center,
         priority: 10,
       );

  // ── Control ─────────────────────────────────────────────────

  void moveTo(Vector2 newPos) {
    _fromPos = position.clone();
    _toPos = newPos.clone();
    _slideProgress = 0;
    isSliding = true;
  }

  void markAsNew() {
    isSpawning = true;
    _spawnProgress = 0;
    _visualScale = 0.0;
  }

  void setPendingValue(int v) {
    _pendingValue = v;
  }

  void markAsAbsorbed() {
    isAbsorbed = true;
  }

  void markAsMerging() {
    isMerging = true;
    _mergeProgress = 0;
  }

  // ── Update ──────────────────────────────────────────────────

  @override
  void update(double dt) {
    super.update(dt);

    if (isSliding) {
      _slideProgress = (_slideProgress + dt / G248Timings.slideDuration).clamp(
        0.0,
        1.0,
      );
      position.setFrom(_fromPos + (_toPos - _fromPos) * _slideProgress);
      if (_slideProgress >= 1.0) {
        isSliding = false;
        if (_pendingValue != null) {
          value = _pendingValue!;
          _pendingValue = null;
          markAsMerging();
        }
      }
    }

    if (isSpawning) {
      _spawnProgress = (_spawnProgress + dt / G248Timings.spawnDuration).clamp(
        0.0,
        1.0,
      );
      _visualScale = _easeOutCubic(_spawnProgress);
      if (_spawnProgress >= 1.0) {
        isSpawning = false;
        _visualScale = 1.0;
      }
    }

    if (isMerging) {
      _mergeProgress = (_mergeProgress + dt / G248Timings.mergeDuration).clamp(
        0.0,
        1.0,
      );
      final pulse = _mergeProgress <= 0.5
          ? 1.0 + (_mergeProgress * 0.6)
          : 1.0 + ((1.0 - _mergeProgress) * 0.6);
      _visualScale = pulse;
      if (_mergeProgress >= 1.0) {
        isMerging = false;
        _visualScale = 1.0;
      }
    }
  }

  double _easeOutCubic(double t) => 1 - math.pow(1 - t, 3).toDouble();

  // ── Render ──────────────────────────────────────────────────

  @override
  void render(Canvas canvas) {
    // Apply visual scale around the tile center
    final hasScale = _visualScale != 1.0;
    if (hasScale) {
      canvas.save();
      final cx = size.x / 2;
      final cy = size.y / 2;
      canvas.translate(cx, cy);
      canvas.scale(_visualScale, _visualScale);
      canvas.translate(-cx, -cy);
    }

    // Draw from (0, 0) to (size.x, size.y) — this is the full bounding box
    // in render's local space (Flame already translated the canvas by
    // position - size*anchor).
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));

    final bgColor = G248Colors.tileColors[value] ?? G248Colors.tileColorDefault;
    canvas.drawRRect(rrect, Paint()..color = bgColor);

    final textColor =
        G248Colors.tileTextColors[value] ?? G248Colors.tileTextDefault;
    final digitCount = value.toString().length;
    final fontSize = digitCount <= 2
        ? size.x * 0.44
        : digitCount == 3
        ? size.x * 0.35
        : size.x * 0.27;

    final tp = TextPainter(
      text: TextSpan(
        text: value.toString(),
        style: TextStyle(
          color: textColor,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    // Center the number in the tile
    tp.paint(canvas, Offset((size.x - tp.width) / 2, (size.y - tp.height) / 2));

    if (hasScale) {
      canvas.restore();
    }
  }
}
