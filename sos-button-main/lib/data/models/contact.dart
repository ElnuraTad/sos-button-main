import 'package:uuid/uuid.dart';

class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? telegramUsername;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.telegramUsername,
  });

  EmergencyContact copyWith({
    String? name,
    String? phone,
    String? email,
    String? telegramUsername,
  }) =>
      EmergencyContact(
        id: id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        telegramUsername: telegramUsername ?? this.telegramUsername,
      );

  factory EmergencyContact.create({
    required String name,
    required String phone,
    String? email,
    String? telegramUsername,
  }) =>
      EmergencyContact(
        id: const Uuid().v4(),
        name: name,
        phone: phone,
        email: (email ?? '').isEmpty ? null : email,
        telegramUsername: (telegramUsername ?? '').isEmpty ? null : telegramUsername,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'telegramUsername': telegramUsername,
      };

  factory EmergencyContact.fromMap(Map m) => EmergencyContact(
        id: m['id'] as String,
        name: m['name'] as String,
        phone: m['phone'] as String,
        email: m['email'] as String?,
        telegramUsername: m['telegramUsername'] as String?,
      );

  // Phone digits only, no '+', no spaces — needed for wa.me
  String get phoneDigitsOnly => phone.replaceAll(RegExp(r'[^0-9]'), '');
}
