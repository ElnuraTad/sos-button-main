import 'package:shake/shake.dart';

/// Wraps the platform shake-detector. Listening starts/stops via [start] / [stop]
/// — keep listener alive only while user is on the home screen so we don't drain
/// battery in the background.
class ShakeService {
  ShakeDetector? _detector;
  bool get active => _detector != null;

  void start(void Function() onShake) {
    if (_detector != null) return;
    _detector = ShakeDetector.autoStart(
      onPhoneShake: (_) => onShake(),
      shakeThresholdGravity: 2.7,
      shakeSlopTimeMS: 500,
      shakeCountResetTime: 3000,
      minimumShakeCount: 2,
    );
  }

  void stop() {
    _detector?.stopListening();
    _detector = null;
  }

  void dispose() => stop();
}
