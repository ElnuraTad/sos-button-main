import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:torch_light/torch_light.dart';

/// Plays a loud beeping siren tone and strobes the camera flashlight.
/// On-device only; intended to attract attention or scare off an attacker.
class SirenService {
  final _player = AudioPlayer();
  Timer? _strobeTimer;
  bool _strobing = false;
  bool _running = false;

  bool get running => _running;

  Future<void> start({bool sound = true, bool strobe = true}) async {
    _running = true;

    if (sound) {
      // We use the system tone via low-level UrlSource. If you ship a custom
      // siren mp3 in assets/, swap this for AssetSource('siren.mp3').
      await _player.setReleaseMode(ReleaseMode.loop);
      try {
        await _player.play(AssetSource('siren.wav'), volume: 1.0);
      } catch (_) {
        // Asset might be missing — fall back silently.
      }
    }

    if (strobe) {
      try {
        _strobeTimer?.cancel();
        _strobeTimer = Timer.periodic(const Duration(milliseconds: 250), (_) async {
          try {
            if (_strobing) {
              await TorchLight.disableTorch();
            } else {
              await TorchLight.enableTorch();
            }
            _strobing = !_strobing;
          } catch (_) {
            // No torch on this device.
          }
        });
      } catch (_) {}
    }
  }

  Future<void> stop() async {
    _running = false;
    _strobeTimer?.cancel();
    _strobeTimer = null;
    try {
      await _player.stop();
    } catch (_) {}
    try {
      await TorchLight.disableTorch();
    } catch (_) {}
    _strobing = false;
  }

  Future<void> dispose() async {
    await stop();
    await _player.dispose();
  }
}
