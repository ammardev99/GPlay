/// High-level state of a Knife Hit session.
///
/// Owned by [KnifeHitGame]. The game's UI overlays and input guards
/// key off this value rather than juggling separate booleans.
enum GameState {
  /// Start overlay is visible; taps do nothing.
  menu,

  /// Player can throw knives; collisions are resolved.
  playing,

  /// A knife clanked off another. Waiting on retry / menu.
  gameOver,

  /// All knives stuck. Waiting on next / menu.
  levelComplete,
}