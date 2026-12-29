/// Data describing one level of Knife Hit.
class LevelModel {
  /// 1-based level number. Used for ordering and progression checks.
  final int id;

  /// Rotation speed in radians per second. Always positive.
  /// The actual signed speed depends on [rotationDirection].
  final double rotationSpeed;

  /// How many knives the player must land to clear the level.
  final int knifeCount;

  /// Boss levels feature a bigger log and usually a mid-level reversal.
  final bool isBoss;

  /// Radius of the log in game-world pixels.
  final double logRadius;

  /// Optional asset override for the target image.
  /// Falls back to the default log if null.
  final String? targetAsset;

  /// +1 = clockwise, -1 = counter-clockwise.
  final int rotationDirection;

  const LevelModel({
    required this.id,
    required this.rotationSpeed,
    required this.knifeCount,
    this.isBoss = false,
    this.logRadius = 100.0,
    this.targetAsset,
    this.rotationDirection = 1,
  });

  /// Signed rotation speed in radians/sec (positive = CW, negative = CCW).
  double get signedRotationSpeed => rotationSpeed * rotationDirection;

  /// Difficulty-preset generator for levels 1..N.
  ///
  /// - Speed grows by 0.15 rad/s per level (capped at 3.5).
  /// - Every 2 levels adds one more knife (clamped 4..12).
  /// - Every 5th level is a boss level with a bigger log.
  /// - Direction flips every 3 levels to keep the player on their toes.
  factory LevelModel.fromNumber(int number) {
    assert(number >= 1, 'Level numbers start at 1');

    final speed = (0.8 + (number - 1) * 0.15).clamp(0.6, 3.5);
    final knives = (4 + ((number - 1) ~/ 2)).clamp(4, 12);
    final isBoss = number % 5 == 0;
    final direction = (number ~/ 3).isOdd ? -1 : 1;

    return LevelModel(
      id: number,
      rotationSpeed: speed,
      knifeCount: knives,
      isBoss: isBoss,
      logRadius: isBoss ? 125.0 : 100.0,
      rotationDirection: direction,
    );
  }

  LevelModel copyWith({
    int? id,
    double? rotationSpeed,
    int? knifeCount,
    bool? isBoss,
    double? logRadius,
    String? targetAsset,
    int? rotationDirection,
  }) {
    return LevelModel(
      id: id ?? this.id,
      rotationSpeed: rotationSpeed ?? this.rotationSpeed,
      knifeCount: knifeCount ?? this.knifeCount,
      isBoss: isBoss ?? this.isBoss,
      logRadius: logRadius ?? this.logRadius,
      targetAsset: targetAsset ?? this.targetAsset,
      rotationDirection: rotationDirection ?? this.rotationDirection,
    );
  }

  /// A sensible default level list if you don't have a custom progression yet.
  static List<LevelModel> get defaultLevels =>
      List.generate(15, (i) => LevelModel.fromNumber(i + 1));
}