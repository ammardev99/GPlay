import 'package:flutter/material.dart';

import '../game/ttt_game.dart';
import '../services/ttt_storage_service.dart';
import '../utils/ttt_constants.dart';

class TttStartOverlay extends StatelessWidget {
  const TttStartOverlay({super.key, required this.game});

  final TttGame game;

  @override
  Widget build(BuildContext context) {
    final s = TttStorageService.instance;
    final hasHistory = s.wins + s.losses + s.draws > 0;

    return Container(
      color: Colors.black.withValues(alpha: 0.82),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Text(
                'TIC TAC TOE',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'You are X  ·  AI is O',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.6),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              if (hasHistory)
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
                      _stat('${s.wins}W', TttColors.success),
                      const SizedBox(width: 10),
                      _stat('${s.losses}L', TttColors.danger),
                      const SizedBox(width: 10),
                      _stat('${s.draws}D', TttColors.textMuted),
                    ],
                  ),
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: TttColors.xColor,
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
                'Tap an empty cell to place your X',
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

  Widget _stat(String label, Color color) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: color,
      ),
    );
  }
}