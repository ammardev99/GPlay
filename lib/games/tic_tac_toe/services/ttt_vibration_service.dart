import 'package:vibration/vibration.dart';

class TttVibrationService {
  TttVibrationService._();
  static final TttVibrationService instance = TttVibrationService._();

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

  Future<void> place() => _vibrate(duration: 10, amplitude: 50);
  Future<void> win()   => _vibrate(duration: 40, amplitude: 180);
  Future<void> lose()  => _vibrate(duration: 40, amplitude: 180);
}