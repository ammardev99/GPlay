import 'dart:ui';

class G248Colors {
  static const Color background   = Color(0xFF0E1117);
  static const Color boardBg      = Color(0xFF1A1A2E);
  static const Color cellEmpty    = Color(0xFF2A2A4E);

  // Classic 2048 palette
  static const Map<int, Color> tileColors = {
    2:    Color(0xFFEEE4DA),
    4:    Color(0xFFEDE0C8),
    8:    Color(0xFFF2B179),
    16:   Color(0xFFF59563),
    32:   Color(0xFFF67C5F),
    64:   Color(0xFFF65E3B),
    128:  Color(0xFFEDCF72),
    256:  Color(0xFFEDCC61),
    512:  Color(0xFFEDC850),
    1024: Color(0xFFEDC53F),
    2048: Color(0xFFEDC22E),
  };

  static const Map<int, Color> tileTextColors = {
    2:   Color(0xFF776E65),
    4:   Color(0xFF776E65),
    8:   Color(0xFFFFFFFF),
    16:  Color(0xFFFFFFFF),
    32:  Color(0xFFFFFFFF),
    64:  Color(0xFFFFFFFF),
    128: Color(0xFFFFFFFF),
    256: Color(0xFFFFFFFF),
    512: Color(0xFFFFFFFF),
    1024: Color(0xFFFFFFFF),
    2048: Color(0xFFFFFFFF),
  };

  static const Color tileColorDefault = Color(0xFF3C3A32);
  static const Color tileTextDefault  = Color(0xFFFFFFFF);

  static const Color accent     = Color(0xFFFFE66D);
  static const Color success    = Color(0xFF2ED573);
  static const Color danger     = Color(0xFFFF4757);
  static const Color text       = Color(0xFFFFFFFF);
  static const Color textMuted  = Color(0xB3FFFFFF);
}

class G248Audio {
  static const String bgm   = 'bgm.mp3';
  static const String slide = 'slide.mp3';
  static const String merge = 'merge.mp3';
  static const String win   = 'win.mp3';
  static const String lose  = 'lose.mp3';
}

class G248Sizes {
  static const int gridSize = 4;
  static const double boardRatio = 0.85;
  static const double cellPaddingRatio = 0.06;
}

class G248Timings {
  static const double slideDuration = 0.15;   // seconds
  static const double spawnDuration = 0.15;
  static const double mergeDuration = 0.20;
}