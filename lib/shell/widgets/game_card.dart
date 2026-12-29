import 'package:flutter/material.dart';

import '../models/game_info.dart';

class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.game, required this.onTap});

  final GameInfo game;
  final VoidCallback onTap;

  Color get _badgeColor {
    switch (game.status) {
      case GameStatus.completed:
        return const Color(0xFF2ED573);
      case GameStatus.inProgress:
        return const Color(0xFFFFBE0B);
      case GameStatus.planned:
        return const Color(0xFF6E7280);
    }
  }

  String get _badgeText {
    if (game.isPlayable) {
      return game.status == GameStatus.inProgress ? 'WIP' : 'PLAY';
    }
    return 'SOON';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: game.accentColor.withValues(alpha: 0.15),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: const Color(0xFF151A23),
            border: Border.all(
              color: game.accentColor.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top row: icon + badge ────────────────────────
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: game.accentColor.withValues(alpha: 0.18),
                      ),
                      child: Icon(
                        game.icon,
                        color: game.accentColor,
                        size: 24,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: _badgeColor.withValues(alpha: 0.18),
                      ),
                      child: Text(
                        _badgeText,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: _badgeColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // ── Title ────────────────────────────────────────
                Text(
                  game.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                // ── Category ─────────────────────────────────────
                Text(
                  game.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: game.accentColor.withValues(alpha: 0.9),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}