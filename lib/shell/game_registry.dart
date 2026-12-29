import 'package:flutter/material.dart';

import '../games/car_lane_dodger/gcar.dart';
import '../games/knife_hit/game/knife_hit_game.dart';
import '../games/memory_match/mmm.dart';
import '../games/number_merge_2048/g248.dart';
import '../games/tic_tac_toe/ttt.dart';
import 'models/game_info.dart';
import 'widgets/game_host_screen.dart';

/// The single source of truth for the GPlay catalog.
///
/// To add or wire a game:
///   1. Build a [FlameGame] subclass (e.g. `KnifeHitGame`).
///   2. Point `builder` at a [GameHostScreen] wrapping a new instance.
///   3. Flip `status` to [GameStatus.completed] when done.
class GameRegistry {
  GameRegistry._(); // no instances

  static final List<GameInfo> games = [
    // ───────────────────────── COMPLETED ─────────────────────────
    GameInfo(
      id: 'flappy_bird',
      title: 'Flappy Bird Tap',
      tagline: 'Tap to flap, dodge pipes',
      category: 'Arcade',
      status: GameStatus.completed,
      icon: Icons.flutter_dash,
      accentColor: const Color(0xFFFFC93C),
      // TOD: wire Flappy Bird screen
      // builder: (context) => GameHostScreen(
      //   game: FlappyBirdGame(),
      //   title: 'Flappy Bird Tap',
      // ),
      builder: null,
    ),
    GameInfo(
      id: 'dino_run',
      title: 'Dino Run',
      tagline: 'Endless runner — jump & slide',
      category: 'Endless Runner',
      status: GameStatus.completed,
      icon: Icons.directions_run,
      accentColor: const Color(0xFF6C63FF),
      // TOD: wire Dino Run screen
      // builder: (context) => GameHostScreen(
      //   game: DinoRunGame(),
      //   title: 'Dino Run',
      // ),
      builder: null,
    ),

    // ───────────────────────── IN PROGRESS ───────────────────────
    GameInfo(
      id: 'knife_hit',
      title: 'Knife Hit',
      tagline: 'Tap to throw. Don’t hit.',
      category: 'Reflex Arcade',
      status: GameStatus.inProgress,
      icon: Icons.content_cut,
      accentColor: const Color(0xFFFF6B6B),
      builder: (context) =>
          GameHostScreen(game: KnifeHitGame(), title: 'Knife Hit'),
    ),

    // ───────────────────────── PLANNED ───────────────────────────
    GameInfo(
      id: 'tower_builder',
      title: 'Tower Builder',
      tagline: 'Stack, balance, repeat',
      category: 'Hyper-Casual',
      status: GameStatus.planned,
      icon: Icons.apartment,
      accentColor: const Color(0xFF4ECDC4),
    ),
    GameInfo(
      id: 'color_switch',
      title: 'Color Switch',
      tagline: 'Match the color to pass',
      category: 'Reflex Arcade',
      status: GameStatus.planned,
      icon: Icons.color_lens,
      accentColor: const Color(0xFFFFBE0B),
    ),
    GameInfo(
      id: 'car_lane_dodger',
      title: 'Car Lane Dodger',
      tagline: 'Weave through traffic',
      category: 'Racing Arcade',
      status: GameStatus.inProgress,
      icon: Icons.directions_car,
      accentColor: const Color(0xFF00B4D8),
      builder: (context) =>
          GameHostScreen(game: GcarGame(), title: 'Car Lane Dodger'),
    ),
    GameInfo(
      id: 'number_merge_2048',
      title: '2048',
      tagline: 'Merge the numbers',
      category: 'Puzzle',
      status: GameStatus.inProgress,
      icon: Icons.grid_4x4,
      accentColor: const Color(0xFF9D4EDD),
      builder: (context) => GameHostScreen(game: G248Game(), title: '2048'),
    ),
    GameInfo(
      id: 'tic_tac_toe',
      title: 'Tic Tac Toe',
      tagline: 'Three in a row',
      category: 'Board Game',
      status: GameStatus.inProgress,
      icon: Icons.grid_3x3,
      accentColor: const Color(0xFFFF7B00),
      builder: (context) =>
          GameHostScreen(game: TttGame(), title: 'Tic Tac Toe'),
    ),
    GameInfo(
      id: 'sudoku_daily',
      title: 'Sudoku Daily',
      tagline: 'One puzzle a day',
      category: 'Puzzle',
      status: GameStatus.planned,
      icon: Icons.calculate,
      accentColor: const Color(0xFF06D6A0),
    ),
    GameInfo(
      id: 'memory_match',
      title: 'Memory Match',
      tagline: 'Flip & match the pairs',
      category: 'Brain Game',
      status: GameStatus.inProgress,
      icon: Icons.psychology,
      accentColor: const Color(0xFFFF80AB),
      builder: (context) =>
          GameHostScreen(game: MmmGame(), title: 'Memory Match'),
    ),
    GameInfo(
      id: 'brick_breaker',
      title: 'Brick Breaker',
      tagline: 'Bounce, break, clear',
      category: 'Arcade',
      status: GameStatus.planned,
      icon: Icons.layers_clear,
      accentColor: const Color(0xFF74C0FC),
    ),
    GameInfo(
      id: 'fruit_slice',
      title: 'Fruit Slice',
      tagline: 'Swipe to slice',
      category: 'Arcade',
      status: GameStatus.planned,
      icon: Icons.local_dining,
      accentColor: const Color(0xFFFF4D6D),
    ),
    GameInfo(
      id: 'helix_jump',
      title: 'Helix Jump',
      tagline: 'Drop through the rings',
      category: 'Hyper-Casual',
      status: GameStatus.planned,
      icon: Icons.rotate_right,
      accentColor: const Color(0xFF8E7DBE),
    ),
    GameInfo(
      id: 'maze_escape',
      title: 'Maze Escape',
      tagline: 'Find the exit',
      category: 'Puzzle',
      status: GameStatus.planned,
      icon: Icons.route,
      accentColor: const Color(0xFF00B894),
    ),
    GameInfo(
      id: 'space_shooter',
      title: 'Space Shooter',
      tagline: 'Blast the invaders',
      category: 'Space Arcade',
      status: GameStatus.planned,
      icon: Icons.rocket_launch,
      accentColor: const Color(0xFF9B5DE5),
    ),
  ];
}
