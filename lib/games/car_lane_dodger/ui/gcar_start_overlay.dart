import 'package:flutter/material.dart';

import '../game/gcar_game.dart';
import '../services/gcar_storage_service.dart';
import '../utils/gcar_constants.dart';

class GcarGameOverOverlay extends StatelessWidget {
  const GcarGameOverOverlay({super.key, required this.game});

  final GcarGame game;

  @override
  Widget build(BuildContext context) {
    final best = GcarStorageService.instance.highScore;
    final score = game.score;
    final isNewBest = score > 0 && score >= best;

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.car_crash,
                color: Color(0xFFFF4757),
                size: 72,
              ),
              const SizedBox(height: 12),
              const Text(
                'CRASHED',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$score m',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFFFE66D),
                  letterSpacing: 1,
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
                  'BEST  $best m',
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
                  GcarOverlayButton(
                    label: 'MENU',
                    icon: Icons.home_outlined,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  GcarOverlayButton(
                    label: 'RETRY',
                    icon: Icons.refresh_rounded,
                    isPrimary: true,
                    onTap: game.restartGame,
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

class GcarOverlayButton extends StatelessWidget {
  const GcarOverlayButton({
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
        ? GcarColors.player
        : Colors.white.withValues(alpha: 0.1);
    final fg = isPrimary ? const Color(0xFF0E1117) : Colors.white70;
    final border = isPrimary
        ? GcarColors.player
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