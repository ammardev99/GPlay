import 'package:flutter/material.dart';

import '../game/g248_game.dart';
import '../services/g248_storage_service.dart';
import '../utils/g248_constants.dart';

class G248GameOverOverlay extends StatelessWidget {
  const G248GameOverOverlay({super.key, required this.game});

  final G248Game game;

  @override
  Widget build(BuildContext context) {
    final s = G248StorageService.instance;
    final score = game.score;
    final isNewBest = score > 0 && score >= s.bestScore;

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.grid_4x4,
                color: G248Colors.danger,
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
                'No more moves',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.65),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              // Score card
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white.withValues(alpha: 0.08),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'SCORE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                        color: G248Colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$score',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: G248Colors.accent,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (isNewBest)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: G248Colors.accent.withValues(alpha: 0.18),
                    border: Border.all(
                      color: G248Colors.accent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Text(
                    'NEW BEST',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: G248Colors.accent,
                    ),
                  ),
                )
              else if (s.bestScore > 0)
                Text(
                  'BEST  ${s.bestScore}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _OverlayButton(
                    label: 'MENU',
                    icon: Icons.home_outlined,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  _OverlayButton(
                    label: 'PLAY AGAIN',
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

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({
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
        ? G248Colors.accent
        : Colors.white.withValues(alpha: 0.1);
    final fg = isPrimary ? const Color(0xFF0E1117) : Colors.white70;
    final border = isPrimary
        ? G248Colors.accent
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