import 'package:flutter/material.dart';

/// Central place for all Knife Hit visual and timing constants.
/// Keep magic numbers out of components — reference these instead.
class GPlayColors {
  static const Color primary      = Color(0xFFFF6B6B);
  static const Color secondary    = Color(0xFF4ECDC4);
  static const Color background   = Color(0xFF1A1A2E);
  static const Color surface      = Color(0xFF16213E);
  static const Color accent       = Color(0xFFFFE66D);
  static const Color text         = Color(0xFFFFFFFF);
  static const Color textMuted    = Color(0xFFB8B8D0);

  static const Color wood         = Color(0xFFB5651D);
  static const Color woodDark     = Color(0xFF8B4513);
  static const Color metal        = Color(0xFFD0D0D0);
  static const Color metalDark    = Color(0xFF808080);

  static const Color danger       = Color(0xFFFF4757);
  static const Color success      = Color(0xFF2ED573);
}

/// Logical sizes (in game-world pixels, before any camera zoom).
class GPlaySizes {
  static const double knifeWidth        = 24.0;
  static const double knifeHeight       = 80.0;
  static const double knifeThickness    = 8.0;
  static const double knifeTipOffset    = 4.0; // extra margin for collision

  static const double logRadiusMin      = 80.0;
  static const double logRadiusMax      = 140.0;
  static const double logRadiusBoss     = 125.0;

  static const double knifeSpawnPadding = 40.0;
  static const double cameraShakeIntensity = 6.0;
}

/// Durations in seconds — Flame's update loop uses seconds, not ms.
class GPlayDurations {
  static const double throwAnim          = 0.15;
  static const double cameraShake        = 0.08;
  static const double hitFlash           = 0.10;
  static const double failDelay          = 1.20;
  static const double levelCompleteDelay = 1.50;
  static const double particleLifetime   = 0.60;
}

/// Audio file paths — relative to the audio prefix set in AudioService.
class GPlayAudio {
  static const String throwSfx    = 'throw.mp3';
  static const String stickSfx    = 'stick.mp3';
  static const String failSfx     = 'fail.mp3';
  static const String bgm         = 'bgm.mp3';
}