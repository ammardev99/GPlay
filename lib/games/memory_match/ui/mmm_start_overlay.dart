import 'package:flutter/material.dart';

import '../game/mmm_game.dart';
import '../services/mmm_storage_service.dart';
import '../utils/mmm_constants.dart';

class MmmStartOverlay extends StatelessWidget {
  const MmmStartOverlay({super.key, required this.game});

  final MmmGame game;

  @override
  Widget build(BuildContext context) {
    final s = MmmStorageService.instance;

    return Container(
      color: Colors.black.withValues(alpha: 0.82),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Text(
                'MEMORY MATCH',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Find all 8 pairs in fewer moves',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.6),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              if (s.bestMoves > 0 || s.gamesWon > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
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
                      if (s.bestMoves > 0) ...[
                        const Icon(
                          Icons.emoji_events,
                          size: 16,
                          color: MmmColors.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'BEST  ${s.bestMoves}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                            color: Colors.white,
                          ),
                        ),
                      ],
                      if (s.bestMoves > 0 && s.gamesWon > 0)
                        const SizedBox(width: 14),
                      if (s.gamesWon > 0)
                        Text(
                          '${s.gamesWon} WON',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                    ],
                  ),
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: MmmColors.accent,
                    foregroundColor: const Color(0xFF0E1117),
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
                'Tap two cards to reveal them',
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