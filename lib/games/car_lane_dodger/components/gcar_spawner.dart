import 'dart:math' as math;

import 'package:flame/components.dart';

import '../game/gcar_config.dart';
import '../game/gcar_game.dart';
import '../game/gcar_state.dart';
import '../utils/gcar_constants.dart';
import 'gcar_obstacle.dart';

/// Spawns oncoming cars at the top of the screen.
class GcarSpawner extends Component with HasGameReference<GcarGame> {
  double _timeSinceLastSpawn = 0;
  int _lastSpawnLane = -1;
  final math.Random _random = math.Random();

  void reset() {
    _timeSinceLastSpawn = 0;
    _lastSpawnLane = -1;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.currentState != GcarState.playing) return;

    // Interpolate spawn interval based on current speed
    final speedRatio = ((game.currentSpeed - GcarConfig.baseSpeed) /
            (GcarConfig.maxSpeed - GcarConfig.baseSpeed))
        .clamp(0.0, 1.0);
    final interval = GcarConfig.baseSpawnInterval -
        (GcarConfig.baseSpawnInterval - GcarConfig.minSpawnInterval) *
            speedRatio;

    _timeSinceLastSpawn += dt;
    if (_timeSinceLastSpawn >= interval) {
      _timeSinceLastSpawn = 0;
      _spawn();
    }
  }

  void _spawn() {
    final lane = _pickLane();
    _lastSpawnLane = lane;

    final laneWidth = game.size.x / GcarConfig.laneCount;
    final x = laneWidth * (lane + 0.5);
    final y = -GcarConfig.obstacleCarHeight;

    // Alternate colors slightly for visual variety
    final color = _random.nextBool()
        ? GcarColors.obstacle
        : GcarColors.obstacleAlt;

    game.add(
      GcarObstacle(
        lane: lane,
        startPosition: Vector2(x, y),
        color: color,
      ),
    );
  }

  int _pickLane() {
    final laneCount = GcarConfig.laneCount;
    if (_lastSpawnLane == -1) return _random.nextInt(laneCount);

    // 70% chance to pick a different lane — avoids consecutive wall patterns
    if (_random.nextDouble() < 0.7) {
      final options = List.generate(laneCount, (i) => i)
        ..remove(_lastSpawnLane);
      return options[_random.nextInt(options.length)];
    }
    return _random.nextInt(laneCount);
  }
}