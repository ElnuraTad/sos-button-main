import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models/contact.dart';

class MessagingService {
  /// Open WhatsApp chat with prefilled message for a single contact.
  /// Returns true if a handler app was launched.
  Future<bool> openWhatsApp({
    required EmergencyContact contact,
    required String message,
  }) async {
    final phone = contact.phoneDigitsOnly;
    if (phone.isEmpty) return false;
    final uri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Open Telegram. If username known, direct chat. Otherwise compose-and-pick.
  Future<bool> openTelegram({
    required EmergencyContact contact,
    required String message,
  }) async {
    final encoded = Uri.encodeComponent(message);
    final username = contact.telegramUsername?.replaceFirst(RegExp(r'^@'), '');
    final uri = (username != null && username.isNotEmpty)
        ? Uri.parse('https://t.me/$username?text=$encoded')
        // tg://msg_url is the share-compose intent — works without contact
        : Uri.parse('tg://msg_url?url=&text=$encoded');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Native SMS composer with multiple recipients, prefilled body.
  Future<bool> openSms({
    required List<EmergencyContact> contacts,
    required String message,
  }) async {
    final recipients = contacts
        .map((c) => c.phone)
        .where((p) => p.trim().isNotEmpty)
        .toList();
    if (recipients.isEmpty) return false;
    // sms:phone1,phone2?body=...
    final to = recipients.join(',');
    final uri = Uri.parse('sms:$to?body=${Uri.encodeComponent(message)}');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Native mail composer with multiple recipients.
  Future<bool> openEmail({
    required List<EmergencyContact> contacts,
    required String message,
    String subject = 'SOS — I need help',
  }) async {
    final emails = contacts
        .map((c) => c.email)
        .whereType<String>()
        .where((e) => e.trim().isNotEmpty)
        .toList();
    if (emails.isEmpty) return false;
    final to = emails.join(',');
    final uri = Uri.parse(
      'mailto:$to?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(message)}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Native share sheet — covers any messaging app on the device.
  Future<bool> shareToOthers(String message) async {
    await Share.share(message, subject: 'SOS — I need help');
    return true;
  }

  /// Direct dial — useful for emergency numbers.
  Future<bool> call(String number) async {
    final uri = Uri.parse('tel:$number');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
