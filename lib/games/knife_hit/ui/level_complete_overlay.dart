import 'package:flutter/material.dart';

import '../game/knife_hit_game.dart';
import 'game_over_screen.dart'; // reuses KnifeOverlayButton

/// Shown when all knives have been stuck in the log.
///
/// Exposes **MENU** (back to GPlay shell) and **NEXT** (advance level).
class KnifeHitLevelCompleteOverlay extends StatelessWidget {
  const KnifeHitLevelCompleteOverlay({super.key, required this.game});

  final KnifeHitGame game;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF2ED573),
                size: 88,
              ),
              const SizedBox(height: 12),
              const Text(
                'LEVEL CLEAR',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Level ${game.level.id} complete',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.65),
                  letterSpacing: 1.5,
                ),
              ),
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
                    label: 'NEXT',
                    icon: Icons.arrow_forward_rounded,
                    isPrimary: true,
                    onTap: game.nextLevel,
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