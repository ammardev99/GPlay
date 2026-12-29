import 'dart:ui';

import 'package:flame/components.dart';

import '../game/knife_hit_game.dart';
import '../models/level_model.dart';
import '../services/audio_service.dart';
import '../services/vibration_service.dart';
import '../utils/collision_utils.dart';
import '../utils/constants.dart';
import 'throwable_knife.dart';

/// Orchestrates throw → stick → win / lose for a single level.
///
/// Lives in the game's component tree (so `game` reference works and
/// disposal is automatic), but renders nothing.
class KnifeHitManager extends Component
    with HasGameReference<KnifeHitGame> {
  final LevelModel level;

  int _knivesRemaining;
  ThrowableKnife? _activeKnife;
  bool _resolved = false;

  KnifeHitManager({required this.level})
      : _knivesRemaining = level.knifeCount;

  int get knivesRemaining => _knivesRemaining;
  bool get hasActiveKnife => _activeKnife != null;
  bool get isResolved => _resolved;

  // ---------------------------------------------------------------
  // Player input.
  // ---------------------------------------------------------------

  /// Called by the game when the player taps the screen.
  void onPlayerTap() {
    if (_resolved) return;
    if (_activeKnife != null) return; // one throw in flight at a time

    final startPosition = Vector2(
      game.size.x / 2,
      game.size.y - 120,
    );

    final knife = ThrowableKnife(startPosition: startPosition);
    _activeKnife = knife;
    game.add(knife);

    AudioService.instance.throwKnife();
  }

  // ---------------------------------------------------------------
  // Hit resolution.
  // ---------------------------------------------------------------

  /// Called by [ThrowableKnife] when its tip reaches the log.
  void onKnifeReachedLog(
    ThrowableKnife knife,
    Offset tipWorldPosition,
  ) {
    if (_activeKnife != knife) return;
    _activeKnife = null;
    knife.removeFromParent();

    final log = game.logTarget;
    final localAngle = log.localAngleOf(tipWorldPosition);
    final angularWidth = knifeAngularWidth(
      GPlaySizes.knifeThickness,
      log.radius,
    );

    // ── Collision: did we hit another stuck knife? ───────────────
    if (log.wouldCollide(localAngle, angularWidth)) {
      _resolved = true;
      AudioService.instance.fail();
      VibrationService.instance.fail();
      game.onLevelFailed();
      return;
    }

    // ── Success: stick the knife ─────────────────────────────────
    log.stickKnife(localAngle);
    game.spawnHitEffect(tipWorldPosition);
    AudioService.instance.stickKnife();
    VibrationService.instance.hit();

    _knivesRemaining--;

    if (_knivesRemaining <= 0) {
      _resolved = true;
      AudioService.instance.levelComplete();
      VibrationService.instance.success();
      game.onLevelComplete();
    }
  }

  // ---------------------------------------------------------------
  // Cleanup.
  // ---------------------------------------------------------------

  void dispose() {
    _activeKnife?.removeFromParent();
    _activeKnife = null;
    _resolved = true;
  }
}