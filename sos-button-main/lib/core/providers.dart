import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_settings.dart';
import '../data/models/contact.dart';
import '../services/audio_recorder_service.dart';
import '../services/battery_service.dart';
import '../services/location_service.dart';
import '../services/messaging_service.dart';
import '../services/native_bridge.dart';
import '../services/notifications_service.dart';
import '../services/shake_service.dart';
import '../services/siren_service.dart';
import '../services/sos_service.dart';
import '../services/storage_service.dart';

/// Provided in main.dart via overrideWithValue once Hive is initialised.
final storageProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageProvider must be overridden in ProviderScope');
});

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());
final messagingServiceProvider = Provider<MessagingService>((ref) => MessagingService());
final batteryServiceProvider = Provider<BatteryService>((ref) => BatteryService());
final shakeServiceProvider = Provider<ShakeService>((ref) {
  final s = ShakeService();
  ref.onDispose(s.dispose);
  return s;
});
final audioRecorderProvider = Provider<AudioRecorderService>((ref) {
  final s = AudioRecorderService();
  ref.onDispose(s.dispose);
  return s;
});
final sirenServiceProvider = Provider<SirenService>((ref) {
  final s = SirenService();
  ref.onDispose(s.dispose);
  return s;
});
final notificationsServiceProvider = Provider<NotificationsService>((ref) {
  return NotificationsService();
});
final nativeBridgeProvider = Provider<NativeBridge>((ref) => NativeBridge());

final sosServiceProvider = Provider<SosService>(
  (ref) => SosService(
    ref.watch(locationServiceProvider),
    ref.watch(batteryServiceProvider),
  ),
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(storageProvider).loadSettings();

  Future<void> _commit(AppSettings next) async {
    state = next;
    await ref.read(storageProvider).saveSettings(next);
  }

  Future<void> setLanguage(String code) => _commit(state.copyWith(langCode: code));
  Future<void> setOnboardingDone() => _commit(state.copyWith(onboardingDone: true));
  Future<void> setMessageTemplate(String t) => _commit(state.copyWith(messageTemplate: t));
  Future<void> setCountdown(int s) => _commit(state.copyWith(countdownSeconds: s));
  Future<void> setShake(bool v) => _commit(state.copyWith(shakeTrigger: v));
  Future<void> setVoiceSafeword(bool v) => _commit(state.copyWith(voiceSafeword: v));
  Future<void> setSafeword(String w) => _commit(state.copyWith(safeword: w));
  Future<void> setAutoRecord(bool v) => _commit(state.copyWith(autoRecordAudio: v));
  Future<void> setSiren(bool v) => _commit(state.copyWith(siren: v));
  Future<void> setFlashlight(bool v) => _commit(state.copyWith(flashlightStrobe: v));
  Future<void> setAttachBattery(bool v) => _commit(state.copyWith(attachBattery: v));
  Future<void> setStealthMode(bool v) => _commit(state.copyWith(stealthMode: v));
  Future<void> setStealthUnlockCode(String v) =>
      _commit(state.copyWith(stealthUnlockCode: v));
  Future<void> setStealthPanicCode(String v) =>
      _commit(state.copyWith(stealthPanicCode: v));
  Future<void> setPremium(bool v) => _commit(state.copyWith(premiumActive: v));
  Future<void> setChannel(SosChannel ch, bool on) {
    return switch (ch) {
      SosChannel.whatsapp => _commit(state.copyWith(channelWhatsApp: on)),
      SosChannel.telegram => _commit(state.copyWith(channelTelegram: on)),
      SosChannel.sms => _commit(state.copyWith(channelSms: on)),
      SosChannel.email => _commit(state.copyWith(channelEmail: on)),
      SosChannel.share => _commit(state.copyWith(channelShare: on)),
    };
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class ContactsNotifier extends Notifier<List<EmergencyContact>> {
  @override
  List<EmergencyContact> build() => ref.read(storageProvider).loadContacts();

  Future<void> upsert(EmergencyContact c) async {
    await ref.read(storageProvider).upsertContact(c);
    state = ref.read(storageProvider).loadContacts();
  }

  Future<void> delete(String id) async {
    await ref.read(storageProvider).deleteContact(id);
    state = ref.read(storageProvider).loadContacts();
  }
}

final contactsProvider =
    NotifierProvider<ContactsNotifier, List<EmergencyContact>>(ContactsNotifier.new);

final localeProvider = Provider<Locale>(
  (ref) => Locale(ref.watch(settingsProvider).langCode),
);

/// "I'm home safe" check-in timer.
class SafeTimerState {
  final DateTime? deadline;
  final Duration originalDuration;
  const SafeTimerState({this.deadline, this.originalDuration = Duration.zero});

  bool get active => deadline != null;
  Duration get remaining {
    if (deadline == null) return Duration.zero;
    final r = deadline!.difference(DateTime.now());
    return r.isNegative ? Duration.zero : r;
  }
}

class SafeTimerNotifier extends Notifier<SafeTimerState> {
  Timer? _ticker;

  @override
  SafeTimerState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const SafeTimerState();
  }

  void start(Duration d) {
    _ticker?.cancel();
    state = SafeTimerState(
      deadline: DateTime.now().add(d),
      originalDuration: d,
    );
    final notif = ref.read(notificationsServiceProvider);
    notif.showSafeTimer(
      title: 'Walk safely home',
      body: 'Tap "I\'m safe" before time runs out.',
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!state.active) {
        t.cancel();
        return;
      }
      // force a state update so listeners refresh
      state = SafeTimerState(
        deadline: state.deadline,
        originalDuration: state.originalDuration,
      );
      if (state.remaining == Duration.zero) {
        t.cancel();
        // Auto-trigger handled by the UI listener.
      }
    });
  }

  void extend(Duration d) {
    if (!state.active) return;
    state = SafeTimerState(
      deadline: state.deadline!.add(d),
      originalDuration: state.originalDuration + d,
    );
  }

  void cancel() {
    _ticker?.cancel();
    state = const SafeTimerState();
    ref.read(notificationsServiceProvider).cancelSafeTimer();
  }
}

final safeTimerProvider =
    NotifierProvider<SafeTimerNotifier, SafeTimerState>(SafeTimerNotifier.new);
