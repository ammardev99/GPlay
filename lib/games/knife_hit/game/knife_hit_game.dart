import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Image;

import '../components/knife_hit_manager.dart';
import '../components/log_target.dart';
import '../components/particles/hit_particle.dart';
import '../components/particles/wood_chip.dart';
import '../components/throwable_knife.dart';
import '../models/level_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../ui/game_over_screen.dart';
import '../ui/hud.dart';
import '../ui/level_complete_overlay.dart';
import '../ui/start_screen.dart';
import '../utils/constants.dart';
import 'game_config.dart';
import 'game_state.dart';

class KnifeHitGame extends FlameGame with TapCallbacks {
  LevelModel level;
  late LogTarget logTarget;
  late KnifeHitManager manager;
  late KnifeHitHud _hud;

  GameState _state = GameState.menu;

  GameState get currentState => _state;
  bool get isGameOver => _state == GameState.gameOver;
  bool get isLevelComplete => _state == GameState.levelComplete;
  bool get isPlaying => _state == GameState.playing;

  KnifeHitGame({LevelModel? level})
    : level = level ?? GameConfig.levelFor(GameConfig.initialLevel);

  @override
  Color backgroundColor() => GPlayColors.background;

@override
Future<void> onLoad() async {
  // Start background music when the game screen opens.
  // AudioService checks whether music is enabled.
  await AudioService.instance.startBgm();

  _setupLevel(level);

  overlays.addEntry(
    'start',
    (_, game) => KnifeHitStartOverlay(game: game as KnifeHitGame),
  );

  overlays.addEntry(
    'game_over',
    (_, game) => KnifeHitGameOverOverlay(game: game as KnifeHitGame),
  );

  overlays.addEntry(
    'level_complete',
    (_, game) => KnifeHitLevelCompleteOverlay(game: game as KnifeHitGame),
  );

  _state = GameState.menu;
  overlays.add('start');
}

  void _setupLevel(LevelModel lvl) {
    logTarget = LogTarget(
      rotationSpeed: lvl.signedRotationSpeed,
      radius: lvl.logRadius,
    );
    logTarget.position = Vector2(
      size.x * GameConfig.knifeSpawnXRatio,
      size.y * GameConfig.logYPositionRatio,
    );
    add(logTarget);

    manager = KnifeHitManager(level: lvl);
    add(manager);

    _hud = KnifeHitHud();
    add(_hud);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_state != GameState.playing) return;
    manager.onPlayerTap();
  }

  void onThrowableKnifeReachedLog(
    ThrowableKnife knife,
    Offset tipWorldPosition,
  ) {
    manager.onKnifeReachedLog(knife, tipWorldPosition);
  }

  void onLevelFailed() {
    _state = GameState.gameOver;
    overlays.add('game_over');
  }

  void onLevelComplete() {
    _state = GameState.levelComplete;
    StorageService.instance.setHighScore(level.id);
    overlays.add('level_complete');
  }

  void startGame() {
    overlays.remove('start');
    _state = GameState.playing;
  }

  void retryLevel() {
    overlays.remove('game_over');
    _resetForLevel(level);
  }

  void nextLevel() {
    overlays.remove('level_complete');
    final next = GameConfig.nextLevelNumber(level.id);
    level = GameConfig.levelFor(next);
    _resetForLevel(level);
  }

  void _resetForLevel(LevelModel newLevel) {
    _state = GameState.playing;

    manager.dispose();
    manager.removeFromParent();
    logTarget.removeFromParent();

    for (final k in children.whereType<ThrowableKnife>().toList()) {
      k.removeFromParent();
    }

    logTarget = LogTarget(
      rotationSpeed: newLevel.signedRotationSpeed,
      radius: newLevel.logRadius,
    );
    logTarget.position = Vector2(
      size.x * GameConfig.knifeSpawnXRatio,
      size.y * GameConfig.logYPositionRatio,
    );
    add(logTarget);

    manager = KnifeHitManager(level: newLevel);
    add(manager);

    _hud.updateLevel(newLevel.id);
  }

  void spawnHitEffect(Offset position) {
    final rand = math.Random();

    for (var i = 0; i < 6; i++) {
      final angle = rand.nextDouble() * math.pi * 2;
      final speed = 80 + rand.nextDouble() * 120;
      add(
        HitParticle(
          position: Vector2(position.dx, position.dy),
          velocity: Vector2(math.cos(angle) * speed, math.sin(angle) * speed),
          color: GPlayColors.accent,
          lifetime: 0.4,
          radius: 2.5,
        ),
      );
    }

    for (var i = 0; i < 5; i++) {
      final angle = (math.pi / 2) + (rand.nextDouble() - 0.5) * 1.2;
      final speed = 60 + rand.nextDouble() * 100;
      add(
        WoodChip(
          position: Vector2(position.dx, position.dy),
          velocity: Vector2(math.cos(angle) * speed, math.sin(angle) * speed),
        ),
      );
    }
  }
}
