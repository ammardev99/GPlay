class GcarConfig {
  GcarConfig._();

  static const int laneCount = 3;

  // Visual sizes (game-world pixels)
  static const double playerCarWidth     = 60;
  static const double playerCarHeight    = 100;
  static const double obstacleCarWidth   = 60;
  static const double obstacleCarHeight  = 100;

  // Player vertical position (fraction from top)
  static const double playerYRatio = 0.85;

  // Speed / difficulty curve
  static const double baseSpeed                = 200;
  static const double maxSpeed                 = 600;
  static const double speedIncreasePerSecond   = 8;

  // Obstacle spawn cadence
  static const double baseSpawnInterval = 1.5;
  static const double minSpawnInterval  = 0.5;

  // Collision hitboxes (fraction of visual size)
  static const double playerHitboxScale   = 0.70;
  static const double obstacleHitboxScale = 0.80;
}