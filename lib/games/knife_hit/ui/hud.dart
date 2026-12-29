import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../game/knife_hit_game.dart';

/// In-game HUD — renders on the game canvas.
///
/// Shows the current level on the left and remaining knives on the right.
/// Cheap to run: only one `TextComponent` on each side, and the knife count
/// text is only rewritten when the value actually changes.
class KnifeHitHud extends PositionComponent
    with HasGameReference<KnifeHitGame> {
  TextComponent? _levelText;
  TextComponent? _knivesText;
  int _lastRemaining = -1;
  int _lastLevelId = -1;

  KnifeHitHud() : super(priority: 100, anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _levelText = TextComponent(
      text: 'LEVEL ${game.level.id}',
      position: Vector2(20, 16),
      anchor: Anchor.topLeft,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xB3FFFFFF), // white70
          letterSpacing: 2.0,
        ),
      ),
    );
    add(_levelText!);

    _knivesText = TextComponent(
      text: '',
      position: Vector2(game.size.x - 20, 14),
      anchor: Anchor.topRight,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: Color(0xFFFFFFFF),
          letterSpacing: 1.0,
        ),
      ),
    );
    add(_knivesText!);

    _refresh();
  }

  /// Called by the game when the level changes so the HUD label stays in sync.
  void updateLevel(int newLevelId) {
    if (newLevelId == _lastLevelId) return;
    _lastLevelId = newLevelId;
    _levelText?.text = 'LEVEL $newLevelId';
  }

  @override
  void update(double dt) {
    super.update(dt);
    _refresh();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = Vector2(size.x, 80);
    _knivesText?.position = Vector2(size.x - 20, 14);
  }

  void _refresh() {
    // Level text
    final currentLevel = game.level.id;
    if (currentLevel != _lastLevelId) {
      _lastLevelId = currentLevel;
      _levelText?.text = 'LEVEL $currentLevel';
    }

    // Knife count text — only rewrite if changed (avoids TextPainter churn)
    final remaining = game.manager.knivesRemaining;
    if (remaining != _lastRemaining) {
      _lastRemaining = remaining;
      _knivesText?.text = '× $remaining';
    }
  }
}