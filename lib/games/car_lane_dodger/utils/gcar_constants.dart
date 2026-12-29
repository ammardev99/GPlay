import 'dart:ui';

class GcarColors {
  static const Color background  = Color(0xFF0E1117);
  static const Color road        = Color(0xFF1A1A2E);
  static const Color laneStripe  = Color(0xFF3A3A4E);
  static const Color barrier     = Color(0xFF4A4A5E);
  static const Color player      = Color(0xFF4ECDC4);
  static const Color obstacle    = Color(0xFFFF6B6B);
  static const Color obstacleAlt = Color(0xFFFFBE0B);
  static const Color accent      = Color(0xFFFFE66D);
  static const Color text        = Color(0xFFFFFFFF);
  static const Color textMuted   = Color(0xFFB8B8D0);
  static const Color danger      = Color(0xFFFF4757);
  static const Color success     = Color(0xFF2ED573);
  static const Color glass       = Color(0xFF1A1A2E);
}

/// Audio files — path relative to the audio prefix set in [GcarAudioService].
class GcarAudio {
  static const String bgm        = 'bgm.mp3';
  static const String crash      = 'crash.mp3';
  static const String laneSwitch = 'lane_switch.mp3';
}