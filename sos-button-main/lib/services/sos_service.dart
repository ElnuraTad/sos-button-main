import '../data/models/app_settings.dart';
import '../data/models/contact.dart';
import 'battery_service.dart';
import 'location_service.dart';

class SosPayload {
  final String message;
  final LocationFix? location;
  final int? batteryPct;
  final List<EmergencyContact> contacts;
  final AppSettings settings;
  final DateTime triggeredAt;

  SosPayload({
    required this.message,
    required this.location,
    required this.batteryPct,
    required this.contacts,
    required this.settings,
    required this.triggeredAt,
  });
}

class SosService {
  final LocationService _location;
  final BatteryService _battery;
  SosService(this._location, this._battery);

  Future<SosPayload> buildPayload({
    required AppSettings settings,
    required List<EmergencyContact> contacts,
  }) async {
    final loc = await _location.getCurrent();
    final batt = settings.attachBattery ? await _battery.level() : null;

    final url = loc?.mapsUrl ?? '(location unavailable)';
    var msg = settings.messageTemplate.replaceAll('{url}', url);
    if (batt != null) {
      msg = '$msg\nBattery: $batt%';
    }
    final time = DateTime.now();
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    msg = '$msg\nTime: $hh:$mm';

    return SosPayload(
      message: msg,
      location: loc,
      batteryPct: batt,
      contacts: contacts,
      settings: settings,
      triggeredAt: time,
    );
  }
}

enum SosChannel { whatsapp, telegram, sms, email, share }

extension SosChannelExt on SosChannel {
  String get keyName => switch (this) {
        SosChannel.whatsapp => 'whatsapp',
        SosChannel.telegram => 'telegram',
        SosChannel.sms => 'sms',
        SosChannel.email => 'email',
        SosChannel.share => 'share',
      };
}
