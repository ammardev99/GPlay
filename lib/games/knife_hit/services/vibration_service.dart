import 'package:vibration/vibration.dart';

/// Thin wrapper around the `vibration` package.
/// Silently no-ops on platforms/devices without a vibrator
/// (Windows desktop, web, old Android without VIBRATE permission).
class VibrationService {
  VibrationService._();
  static final VibrationService instance = VibrationService._();

  bool _hasVibrator = false;
  bool _enabled = true;
  bool _initialized = false;

  // ignore: unnecessary_getters_setters
  bool get enabled => _enabled;
  bool get hasVibrator => _hasVibrator;

  set enabled(bool value) => _enabled = value;

  /// Call once at startup. Cheap and safe to call multiple times.
  Future<void> init() async {
    if (_initialized) return;
    try {
      _hasVibrator = await Vibration.hasVibrator();
    } catch (_) {
      _hasVibrator = false;
    }
    _initialized = true;
  }

  Future<void> _vibrate({required int duration, int amplitude = -1}) async {
    if (!_enabled || !_hasVibrator) return;
    try {
      await Vibration.vibrate(duration: duration, amplitude: amplitude);
    } catch (_) {
      // Ignore platform errors — vibration is never critical.
    }
  }

  // Intensity presets — tuned to feel good on a phone in-hand.
  Future<void> light()  => _vibrate(duration: 10, amplitude: 64);
  Future<void> medium() => _vibrate(duration: 20, amplitude: 128);
  Future<void> heavy()  => _vibrate(duration: 40, amplitude: 200);

  // Semantic aliases so game code reads naturally.
  Future<void> hit()     => light();
  Future<void> fail()    => heavy();
  Future<void> success() => medium();
}