import 'package:flutter/material.dart';

import '../game/knife_hit_game.dart';
import '../services/storage_service.dart';

/// Shown when a knife clanks off another knife.
///
/// Exposes two actions: **MENU** (pop back to GPlay shell) and
/// **RETRY** (reset this level and start playing again).
class KnifeHitGameOverOverlay extends StatelessWidget {
  const KnifeHitGameOverOverlay({super.key, required this.game});

  final KnifeHitGame game;

  @override
  Widget build(BuildContext context) {
    final best = StorageService.instance.highScore;
    final isNewBest = game.level.id > best;

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.close_rounded,
                color: Color(0xFFFF4757),
                size: 72,
              ),
              const SizedBox(height: 12),
              const Text(
                'GAME OVER',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Level ${game.level.id}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.65),
                  letterSpacing: 2,
                ),
              ),
              if (isNewBest) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: const Color(0xFFFFBE0B).withValues(alpha: 0.18),
                    border: Border.all(
                      color: const Color(0xFFFFBE0B).withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Text(
                    'NEW BEST',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: Color(0xFFFFBE0B),
                    ),
                  ),
                ),
              ] else if (best > 0) ...[
                const SizedBox(height: 16),
                Text(
                  'BEST  $best',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  KnifeOverlayButton(
                    label: 'MENU',
                    icon: Icons.home_outlined,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  KnifeOverlayButton(
                    label: 'RETRY',
                    icon: Icons.refresh_rounded,
                    isPrimary: true,
                    onTap: game.retryLevel,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable circular-ish action button used by the game-over and
/// level-complete overlays.
class KnifeOverlayButton extends StatelessWidget {
  const KnifeOverlayButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final bg = isPrimary
        ? const Color(0xFFFF6B6B)
        : Colors.white.withValues(alpha: 0.1);
    final fg = isPrimary ? Colors.white : Colors.white70;
    final border = isPrimary
        ? const Color(0xFFFF6B6B)
        : Colors.white.withValues(alpha: 0.15);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}