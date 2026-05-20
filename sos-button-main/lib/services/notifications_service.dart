import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Thin wrapper around flutter_local_notifications. We use it for:
/// 1. The "I'm home safe" check-in timer running notification.
/// 2. Recording-in-progress indicator.
class NotificationsService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelTimer = 'sos_safe_timer';
  static const _channelStatus = 'sos_status';
  static const _idTimer = 1001;
  static const _idStatus = 1002;

  Future<void> init() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _initialized = true;
  }

  Future<void> showSafeTimer({
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.show(
      _idTimer,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelTimer,
          'Safe-walk timer',
          channelDescription: 'Active when a check-in timer is running',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          showWhen: false,
        ),
      ),
    );
  }

  Future<void> cancelSafeTimer() async {
    await _plugin.cancel(_idTimer);
  }

  Future<void> showRecordingStatus(String body) async {
    await init();
    await _plugin.show(
      _idStatus,
      'SOS recording',
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelStatus,
          'SOS status',
          channelDescription: 'In-progress SOS feedback',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          showWhen: false,
        ),
      ),
    );
  }

  Future<void> cancelStatus() async {
    await _plugin.cancel(_idStatus);
  }
}
