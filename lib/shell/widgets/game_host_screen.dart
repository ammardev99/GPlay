import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../games/car_lane_dodger/gcar.dart';
import '../../games/knife_hit/services/audio_service.dart';
import '../../games/memory_match/mmm.dart';
import '../../games/number_merge_2048/g248.dart';
import '../../games/tic_tac_toe/ttt.dart';

/// Reusable full-screen host for any [FlameGame].
class GameHostScreen extends StatefulWidget {
  const GameHostScreen({super.key, required this.game, required this.title});

  final Game game;
  final String title;

  @override
  State<GameHostScreen> createState() => _GameHostScreenState();
}

class _GameHostScreenState extends State<GameHostScreen> {
  @override
  void dispose() {
    widget.game.pauseEngine();
    AudioService.instance.stopBgm();
    GcarAudioService.instance.stopBgm();
    TttAudioService.instance.stopBgm(); 
    MmmAudioService.instance.stopBgm();
    G248AudioService.instance.stopBgm(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameWidget(game: widget.game),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: _OverlayButton(
                  icon: Icons.arrow_back_ios_new,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.4),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}
