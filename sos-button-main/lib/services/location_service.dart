import 'package:geolocator/geolocator.dart';

class LocationFix {
  final double lat;
  final double lng;
  final double? accuracyMeters;
  final DateTime timestamp;

  LocationFix(this.lat, this.lng, this.accuracyMeters, this.timestamp);

  String get mapsUrl => 'https://maps.google.com/?q=$lat,$lng';
  String get plusCodeUrl => 'https://www.google.com/maps/place/$lat,$lng';
  String get coordsText => '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
}

class LocationService {
  Future<bool> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return perm == LocationPermission.always ||
        perm == LocationPermission.whileInUse;
  }

  Future<LocationFix?> getCurrent({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    if (!await ensurePermission()) return null;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(timeout);
      return LocationFix(
        pos.latitude,
        pos.longitude,
        pos.accuracy,
        pos.timestamp,
      );
    } catch (_) {
      // fall back to last known
      try {
        final last = await Geolocator.getLastKnownPosition();
        if (last == null) return null;
        return LocationFix(
          last.latitude,
          last.longitude,
          last.accuracy,
          last.timestamp,
        );
      } catch (_) {
        return null;
      }
    }
  }
}
