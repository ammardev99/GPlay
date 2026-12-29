import 'package:flutter/material.dart';

import '../game/knife_hit_game.dart';
import '../services/storage_service.dart';

/// Shown once per level entry, before gameplay begins.
///
/// Pressing "TAP TO PLAY" dismisses the overlay — the game's [onTapDown]
/// guard then begins accepting throws.
class KnifeHitStartOverlay extends StatelessWidget {
  const KnifeHitStartOverlay({super.key, required this.game});

  final KnifeHitGame game;

  @override
  Widget build(BuildContext context) {
    final best = StorageService.instance.highScore;

    return Container(
      color: Colors.black.withValues(alpha: 0.82),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // ── Title ────────────────────────────────────────────
              const Text(
                'KNIFE HIT',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'LEVEL ${game.level.id}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 24),
              // ── Best score chip ──────────────────────────────────
              if (best > 0) _BestChip(best: best),
              const Spacer(),
              // ── Play button ──────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: const Color(0xFFFF6B6B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: game.startGame,
                  child: const Text(
                    'TAP TO PLAY',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tap anywhere to throw a knife',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BestChip extends StatelessWidget {
  const _BestChip({required this.best});
  final int best;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events,
            size: 16,
            color: Color(0xFFFFBE0B),
          ),
          const SizedBox(width: 6),
          Text(
            'BEST  $best',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}