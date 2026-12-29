import 'package:flutter/material.dart';

/// Lifecycle state of a game — used only for display badges.
/// A game is "playable" when [GameInfo.builder] is non-null,
/// regardless of status.
enum GameStatus {
  completed,
  inProgress,
  planned,
}

/// Metadata describing one entry in the GPlay catalog.
class GameInfo {
  /// Stable identifier — used for storage keys, analytics, deep links, etc.
  final String id;

  /// Display name shown on the card.
  final String title;

  /// One-line pitch shown under the title.
  final String tagline;

  /// Portfolio category (Arcade, Puzzle, …).
  final String category;

  /// Display badge only. Does not control playability.
  final GameStatus status;

  /// Icon rendered in the card's colored circle.
  final IconData icon;

  /// Accent color for the card's icon + badge.
  final Color accentColor;

  /// Returns the screen that hosts the game.
  /// When null, tapping the card shows [ComingSoonScreen].
  final WidgetBuilder? builder;

  const GameInfo({
    required this.id,
    required this.title,
    required this.tagline,
    required this.category,
    required this.status,
    required this.icon,
    required this.accentColor,
    this.builder,
  });

  /// A game is playable iff a screen builder was wired up.
  bool get isPlayable => builder != null;
}