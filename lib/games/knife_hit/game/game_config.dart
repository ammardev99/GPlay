import '../models/level_model.dart';

/// Central tuning for Knife Hit — the level curve, progression bounds,
/// and gameplay layout constants that depend on level state.
///
/// Visual/timing constants live in `utils/constants.dart`; this file owns
/// "what the game looks like across levels".
class GameConfig {
  GameConfig._(); // no instances

  // ── Progression ─────────────────────────────────────────────

  /// Hard ceiling for the generated curve. Beyond this, `levelFor` clamps.
  static const int maxLevel = 50;

  /// Level the game opens on when no level is explicitly passed.
  static const int initialLevel = 1;

  // ── Layout (as fractions of screen size) ────────────────────

  /// Where the log sits vertically — 1/3 down from the top.
  static const double logYPositionRatio = 0.33;

  /// Where the throwable knife spawns horizontally — dead center.
  static const double knifeSpawnXRatio = 0.5;

  /// Where the throwable knife spawns vertically — 120px above bottom.
  static const double knifeSpawnBottomPadding = 120.0;

  // ── Difficulty curve ────────────────────────────────────────

  /// The full catalog. Lazily built once, then reused.
  ///
  /// To customize a level (e.g. tweak speed), edit
  /// [LevelModel.fromNumber] rather than this list.
  static final List<LevelModel> _levels = List.generate(
    maxLevel,
    (i) => LevelModel.fromNumber(i + 1),
  );

  /// Read-only view of every level. Do not mutate.
  static List<LevelModel> get levels => List.unmodifiable(_levels);

  /// Returns the level for [number], clamped to [1, maxLevel].
  /// Never returns null so the game can always boot.
  static LevelModel levelFor(int number) {
    if (number <= 1) return _levels.first;
    if (number >= maxLevel) return _levels.last;
    return _levels[number - 1];
  }

  /// The next level's number, clamped at [maxLevel].
  static int nextLevelNumber(int current) =>
      (current + 1).clamp(1, maxLevel);

  /// True if [number] is the final configured level.
  static bool isLastLevel(int number) => number >= maxLevel;

  /// Convenience: how many levels are configured.
  static int get levelCount => maxLevel;
}