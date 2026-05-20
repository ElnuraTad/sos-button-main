import 'package:flutter/services.dart';

/// Bridge to native Android. Used so widget / Quick Settings tile taps can
/// fire the SOS flow as soon as the app is opened.
class NativeBridge {
  static const _channel = MethodChannel('com.sosbutton.sos_button/native');

  /// Returns true once if the app was launched (or resumed) with a pending
  /// SOS trigger from the widget or QS tile.
  Future<bool> consumePendingTrigger() async {
    try {
      final v = await _channel.invokeMethod<bool>('consumePendingTrigger');
      return v == true;
    } catch (_) {
      return false;
    }
  }
}
