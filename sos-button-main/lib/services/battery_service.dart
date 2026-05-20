import 'package:battery_plus/battery_plus.dart';

class BatteryService {
  final _b = Battery();

  Future<int?> level() async {
    try {
      return await _b.batteryLevel;
    } catch (_) {
      return null;
    }
  }
}
