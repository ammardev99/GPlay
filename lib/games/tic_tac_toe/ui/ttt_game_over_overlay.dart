import 'package:flutter/material.dart';

import '../game/ttt_game.dart';
import '../game/ttt_state.dart';
import '../services/ttt_storage_service.dart';
import '../utils/ttt_constants.dart';

class TttGameOverOverlay extends StatelessWidget {
  const TttGameOverOverlay({super.key, required this.game});

  final TttGame game;

  @override
  Widget build(BuildContext context) {
    final outcome = game.lastOutcome;

    final (title, subtitle, icon, color) = switch (outcome) {
      TttOutcome.playerWin => (
          'YOU WIN',
          'Three in a row',
          Icons.emoji_events,
          TttColors.success,
        ),
      TttOutcome.aiWin => (
          'YOU LOSE',
          'AI got three in a row',
          Icons.close_rounded,
          TttColors.danger,
        ),
      TttOutcome.draw => (
          'DRAW',
          'Nobody wins this round',
          Icons.handshake,
          TttColors.accent,
        ),
      null => (
          'GAME OVER',
          '',
          Icons.info_outline,
          TttColors.textMuted,
        ),
    };

    final s = TttStorageService.instance;

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 84),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.65),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              // All-time record
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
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
                    const SizedBox(width: 12),
                    _stat('${s.losses}L', TttColors.danger),
                    const SizedBox(width: 12),
                    _stat('${s.draws}D', TttColors.textMuted),
                  ],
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
        ? TttColors.xColor
        : Colors.white.withValues(alpha: 0.1);
    final fg = isPrimary ? const Color(0xFF0E1117) : Colors.white70;
    final border = isPrimary
        ? TttColors.xColor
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