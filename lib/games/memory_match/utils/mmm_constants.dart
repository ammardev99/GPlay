import 'dart:ui';

class MmmColors {
  static const Color background   = Color(0xFF0E1117);
  static const Color boardBg      = Color(0xFF1A1A2E);

  static const Color cardBack     = Color(0xFF2A2A4E);
  static const Color cardBackEdge = Color(0xFF4A4A6E);
  static const Color cardFront    = Color(0xFFF5F5FA);
  static const Color cardFrontEdge = Color(0xFFD0D0E0);
  static const Color cardMatched  = Color(0xFF2ED573);

  static const Color accent       = Color(0xFFFFE66D);
  static const Color success      = Color(0xFF2ED573);
  static const Color danger       = Color(0xFFFF4757);
  static const Color text         = Color(0xFFFFFFFF);
  static const Color textMuted    = Color(0xB3FFFFFF);
}

class MmmAudio {
  static const String bgm   = 'bgm.mp3';
  static const String flip  = 'flip.mp3';
  static const String match = 'match.mp3';
  static const String win   = 'win.mp3';
}

/// Emoji faces. 8 fruits = 8 pairs for a 4×4 board.
const List<String> kMmmEmojis = [
  '🍎', '🍌', '🍇', '🍓',
  '🍒', '🍑', '🍍', '🥝',
];