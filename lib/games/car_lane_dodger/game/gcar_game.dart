// ignore_for_file: must_call_super

import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Image;

import '../components/gcar_obstacle.dart';
import '../components/gcar_player.dart';
import '../components/gcar_road.dart';
import '../components/gcar_spawner.dart';
import '../components/particles/gcar_crash_particle.dart';
import '../services/gcar_audio_service.dart';
import '../services/gcar_storage_service.dart';
import '../services/gcar_vibration_service.dart';
import '../ui/gcar_game_over_overlay.dart';
import '../ui/gcar_hud.dart';
import '../ui/gcar_start_overlay.dart';
import '../utils/gcar_constants.dart';
import 'gcar_config.dart';
import 'gcar_state.dart';

class GcarGame extends FlameGame with TapCallbacks, DragCallbacks {
  late GcarRoad road;
  late GcarPlayer player;
  late GcarSpawner spawner;
  late GcarHud _hud;

  GcarState _state = GcarState.menu;

  double _elapsed = 0;
  double _distance = 0;
  int _score = 0;
  double _currentSpeed = GcarConfig.baseSpeed;

  // Drag state — tracks which pointer owns the drag gesture.
  bool _dragInProgress = false;
  int _dragPointerId = -1;

  // ── Public state API ──────────────────────────────────────────

  GcarState get currentState => _state;
  bool get isPlaying => _state == GcarState.playing;
  bool get isGameOver => _state == GcarState.gameOver;
  int get score => _score;
  double get distance => _distance;
  double get currentSpeed => _currentSpeed;

  @override
  Color backgroundColor() => GcarColors.background;

  @override
  Future<void> onLoad() async {
    road = GcarRoad();
    add(road);

    player = GcarPlayer();
    add(player);

    spawner = GcarSpawner();
    add(spawner);

    _hud = GcarHud();
    add(_hud);

    overlays.addEntry(
      'gcar_start',
      (_, game) => GcarStartOverlay(game: game as GcarGame),
    );
    overlays.addEntry(
      'gcar_game_over',
      (_, game) => GcarGameOverOverlay(game: game as GcarGame),
    );

    overlays.add('gcar_start');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_state != GcarState.playing) return;

    _elapsed += dt;
    _distance += _currentSpeed * dt / 10;
    _score = _distance.floor();

    _currentSpeed =
        (GcarConfig.baseSpeed + _elapsed * GcarConfig.speedIncreasePerSecond)
            .clamp(GcarConfig.baseSpeed, GcarConfig.maxSpeed);
  }

  // ── Tap gesture — quick tap = change lane ────────────────────
  // Note: we use onTapUp (not onTapDown) so that a drag — which fires
  // onTapDown then onTapCancel — never triggers a lane change.

  @override
  void onTapUp(TapUpEvent event) {
    if (_state != GcarState.playing) return;
    if (_dragInProgress) return; // safety: ignore tap during active drag

    final tapX = event.localPosition.x;
    final centerX = size.x / 2;

    if (tapX < centerX) {
      player.moveLeft();
    } else {
      player.moveRight();
    }
    GcarVibrationService.instance.laneSwitch();
    GcarAudioService.instance.laneSwitch();
  }

  // ── Drag gesture — finger down + move = follow ───────────────

  // This method overrides a method annotated as '@mustCallSuper' in 'DragCallbacks', but doesn't invoke the overridden method.
  // This method overrides a method annotated as '@mustCallSuper' in 'DragCallbacks', but doesn't invoke the overridden method.
  // This method overrides a method annotated as '@mustCallSuper' in 'DragCallbacks', but doesn't invoke the overridden method.
  @override
  void onDragStart(DragStartEvent event) {
    if (_state != GcarState.playing) return;
    if (_dragInProgress) return; // ignore secondary fingers

    _dragInProgress = true;
    _dragPointerId = event.pointerId;
    player.beginDrag(event.localPosition.x);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_state != GcarState.playing) return;
    if (!_dragInProgress) return;
    if (event.pointerId != _dragPointerId) return;

    player.updateDrag(event.localEndPosition.x);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    if (event.pointerId != _dragPointerId) return;
    _dragInProgress = false;
    _dragPointerId = -1;
    player.endDrag();
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    if (event.pointerId != _dragPointerId) return;
    _dragInProgress = false;
    _dragPointerId = -1;
    player.endDrag();
  }

  // ── Collision callback from obstacle ─────────────────────────

  void onPlayerCollision(GcarObstacle obstacle) {
    if (_state != GcarState.playing) return;
    _state = GcarState.gameOver;
    _dragInProgress = false;
    _dragPointerId = -1;

    _spawnCrashEffect(obstacle.position);
    GcarAudioService.instance.crash();
    GcarVibrationService.instance.crash();
    GcarStorageService.instance.setHighScore(_score);
    GcarStorageService.instance.incrementTotalRuns();
    GcarAudioService.instance.stopBgm();

    overlays.add('gcar_game_over');
  }

  // ── UI actions ───────────────────────────────────────────────

  void startGame() {
    overlays.remove('gcar_start');
    _state = GcarState.playing;
    _elapsed = 0;
    _distance = 0;
    _score = 0;
    _currentSpeed = GcarConfig.baseSpeed;
    GcarAudioService.instance.startBgm();
  }

  void restartGame() {
    overlays.remove('gcar_game_over');
    _reset();
    _state = GcarState.playing;
    GcarAudioService.instance.startBgm();
  }

  void _reset() {
    for (final o in children.whereType<GcarObstacle>().toList()) {
      o.removeFromParent();
    }
    for (final p in children.whereType<GcarCrashParticle>().toList()) {
      p.removeFromParent();
    }
    spawner.reset();
    player.reset();
    _elapsed = 0;
    _distance = 0;
    _score = 0;
    _currentSpeed = GcarConfig.baseSpeed;
    _dragInProgress = false;
    _dragPointerId = -1;
  }

  void _spawnCrashEffect(Vector2 at) {
    final rand = math.Random();
    for (var i = 0; i < 12; i++) {
      final angle = rand.nextDouble() * math.pi * 2;
      final speed = 100 + rand.nextDouble() * 200;
      add(
        GcarCrashParticle(
          position: at.clone(),
          velocity: Vector2(math.cos(angle) * speed, math.sin(angle) * speed),
          color: i.isEven ? GcarColors.accent : GcarColors.danger,
        ),
      );
    }
  }
}
