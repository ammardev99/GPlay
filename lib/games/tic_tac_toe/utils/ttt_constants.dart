import 'dart:ui';

class TttColors {
  static const Color background = Color(0xFF0E1117);
  static const Color boardBg    = Color(0xFF1A1A2E);
  static const Color gridLine   = Color(0xFF3A3A4E);

  static const Color xColor     = Color(0xFF4ECDC4); // player
  static const Color oColor     = Color(0xFFFF6B6B); // AI

  static const Color accent     = Color(0xFFFFE66D);
  static const Color success    = Color(0xFF2ED573);
  static const Color danger     = Color(0xFFFF4757);

  static const Color text       = Color(0xFFFFFFFF);
  static const Color textMuted  = Color(0xB3FFFFFF);
}

class TttAudio {
  static const String bgm   = 'bgm.mp3';
  static const String place = 'place.mp3';
  static const String win   = 'win.mp3';
  static const String lose  = 'lose.mp3';
}