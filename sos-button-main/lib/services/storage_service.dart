import 'package:hive_flutter/hive_flutter.dart';
import '../data/models/app_settings.dart';
import '../data/models/contact.dart';

class StorageService {
  static const _settingsBox = 'settings_v1';
  static const _contactsBox = 'contacts_v1';
  static const _settingsKey = 'app';

  late final Box _settings;
  late final Box _contacts;

  static Future<StorageService> init() async {
    await Hive.initFlutter();
    final s = StorageService._();
    s._settings = await Hive.openBox(_settingsBox);
    s._contacts = await Hive.openBox(_contactsBox);
    return s;
  }

  StorageService._();

  AppSettings loadSettings() {
    final m = _settings.get(_settingsKey);
    if (m is Map) return AppSettings.fromMap(m);
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings s) async {
    await _settings.put(_settingsKey, s.toMap());
  }

  List<EmergencyContact> loadContacts() {
    final list = _contacts.values.toList();
    return list
        .whereType<Map>()
        .map(EmergencyContact.fromMap)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> upsertContact(EmergencyContact c) async {
    await _contacts.put(c.id, c.toMap());
  }

  Future<void> deleteContact(String id) async {
    await _contacts.delete(id);
  }
}
