import 'package:vibration/vibration.dart';

class MmmVibrationService {
  MmmVibrationService._();
  static final MmmVibrationService instance = MmmVibrationService._();

  bool _hasVibrator = false;
  bool _enabled = true;
  bool _initialized = false;

  // ignore: unnecessary_getters_setters
  bool get enabled => _enabled;
  set enabled(bool v) => _enabled = v;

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
    } catch (_) {}
  }

  Future<void> flip()  => _vibrate(duration: 8,  amplitude: 40);
  Future<void> match() => _vibrate(duration: 18, amplitude: 120);
  Future<void> win()   => _vibrate(duration: 40, amplitude: 200);
}