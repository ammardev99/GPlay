import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../game/gcar_game.dart';

class GcarHud extends PositionComponent with HasGameReference<GcarGame> {
  TextComponent? _scoreText;
  TextComponent? _speedText;
  int _lastScore = -1;

  GcarHud() : super(priority: 100, anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _scoreText = TextComponent(
      text: '0 m',
      position: Vector2(20, 16),
      anchor: Anchor.topLeft,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: Color(0xFFFFFFFF),
          letterSpacing: 1.0,
        ),
      ),
    );
    add(_scoreText!);

    _speedText = TextComponent(
      text: '',
      position: Vector2(game.size.x - 20, 16),
      anchor: Anchor.topRight,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xB3FFFFFF),
          letterSpacing: 1.5,
        ),
      ),
    );
    add(_speedText!);
  }

  @override
  void update(double dt) {
    super.update(dt);

    final score = game.score;
    if (score != _lastScore) {
      _lastScore = score;
      _scoreText?.text = '$score m';
    }

    _speedText?.text = '${game.currentSpeed.round()} km/h';
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = Vector2(size.x, 80);
    _speedText?.position = Vector2(size.x - 20, 16);
  }
}