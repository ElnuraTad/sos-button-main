class AppSettings {
  final String langCode;
  final String messageTemplate;

  // Channels
  final bool channelWhatsApp;
  final bool channelTelegram;
  final bool channelSms;
  final bool channelEmail;
  final bool channelShare;

  // Triggers
  final bool shakeTrigger;
  final bool voiceSafeword;
  final String safeword;

  // Reactions
  final bool autoRecordAudio;
  final bool siren;
  final bool flashlightStrobe;
  final bool attachBattery;

  // Stealth
  final bool stealthMode;
  final String stealthUnlockCode;
  final String stealthPanicCode;

  // Premium (mocked locally — real RevenueCat integration in Phase 4)
  final bool premiumActive;

  // Misc
  final int countdownSeconds;
  final bool onboardingDone;

  const AppSettings({
    this.langCode = 'en',
    this.messageTemplate = 'I need help. This is my location: {url}',
    this.channelWhatsApp = true,
    this.channelTelegram = true,
    this.channelSms = true,
    this.channelEmail = false,
    this.channelShare = true,
    this.shakeTrigger = false,
    this.voiceSafeword = false,
    this.safeword = 'pineapple',
    this.autoRecordAudio = true,
    this.siren = false,
    this.flashlightStrobe = false,
    this.attachBattery = true,
    this.stealthMode = false,
    this.stealthUnlockCode = '911',
    this.stealthPanicCode = '112',
    this.premiumActive = false,
    this.countdownSeconds = 3,
    this.onboardingDone = false,
  });

  AppSettings copyWith({
    String? langCode,
    String? messageTemplate,
    bool? channelWhatsApp,
    bool? channelTelegram,
    bool? channelSms,
    bool? channelEmail,
    bool? channelShare,
    bool? shakeTrigger,
    bool? voiceSafeword,
    String? safeword,
    bool? autoRecordAudio,
    bool? siren,
    bool? flashlightStrobe,
    bool? attachBattery,
    bool? stealthMode,
    String? stealthUnlockCode,
    String? stealthPanicCode,
    bool? premiumActive,
    int? countdownSeconds,
    bool? onboardingDone,
  }) =>
      AppSettings(
        langCode: langCode ?? this.langCode,
        messageTemplate: messageTemplate ?? this.messageTemplate,
        channelWhatsApp: channelWhatsApp ?? this.channelWhatsApp,
        channelTelegram: channelTelegram ?? this.channelTelegram,
        channelSms: channelSms ?? this.channelSms,
        channelEmail: channelEmail ?? this.channelEmail,
        channelShare: channelShare ?? this.channelShare,
        shakeTrigger: shakeTrigger ?? this.shakeTrigger,
        voiceSafeword: voiceSafeword ?? this.voiceSafeword,
        safeword: safeword ?? this.safeword,
        autoRecordAudio: autoRecordAudio ?? this.autoRecordAudio,
        siren: siren ?? this.siren,
        flashlightStrobe: flashlightStrobe ?? this.flashlightStrobe,
        attachBattery: attachBattery ?? this.attachBattery,
        stealthMode: stealthMode ?? this.stealthMode,
        stealthUnlockCode: stealthUnlockCode ?? this.stealthUnlockCode,
        stealthPanicCode: stealthPanicCode ?? this.stealthPanicCode,
        premiumActive: premiumActive ?? this.premiumActive,
        countdownSeconds: countdownSeconds ?? this.countdownSeconds,
        onboardingDone: onboardingDone ?? this.onboardingDone,
      );

  Map<String, dynamic> toMap() => {
        'langCode': langCode,
        'messageTemplate': messageTemplate,
        'channelWhatsApp': channelWhatsApp,
        'channelTelegram': channelTelegram,
        'channelSms': channelSms,
        'channelEmail': channelEmail,
        'channelShare': channelShare,
        'shakeTrigger': shakeTrigger,
        'voiceSafeword': voiceSafeword,
        'safeword': safeword,
        'autoRecordAudio': autoRecordAudio,
        'siren': siren,
        'flashlightStrobe': flashlightStrobe,
        'attachBattery': attachBattery,
        'stealthMode': stealthMode,
        'stealthUnlockCode': stealthUnlockCode,
        'stealthPanicCode': stealthPanicCode,
        'premiumActive': premiumActive,
        'countdownSeconds': countdownSeconds,
        'onboardingDone': onboardingDone,
      };

  factory AppSettings.fromMap(Map m) => AppSettings(
        langCode: (m['langCode'] as String?) ?? 'en',
        messageTemplate: (m['messageTemplate'] as String?) ??
            'I need help. This is my location: {url}',
        channelWhatsApp: (m['channelWhatsApp'] as bool?) ?? true,
        channelTelegram: (m['channelTelegram'] as bool?) ?? true,
        channelSms: (m['channelSms'] as bool?) ?? true,
        channelEmail: (m['channelEmail'] as bool?) ?? false,
        channelShare: (m['channelShare'] as bool?) ?? true,
        shakeTrigger: (m['shakeTrigger'] as bool?) ?? false,
        voiceSafeword: (m['voiceSafeword'] as bool?) ?? false,
        safeword: (m['safeword'] as String?) ?? 'pineapple',
        autoRecordAudio: (m['autoRecordAudio'] as bool?) ?? true,
        siren: (m['siren'] as bool?) ?? false,
        flashlightStrobe: (m['flashlightStrobe'] as bool?) ?? false,
        attachBattery: (m['attachBattery'] as bool?) ?? true,
        stealthMode: (m['stealthMode'] as bool?) ?? false,
        stealthUnlockCode: (m['stealthUnlockCode'] as String?) ?? '911',
        stealthPanicCode: (m['stealthPanicCode'] as String?) ?? '112',
        premiumActive: (m['premiumActive'] as bool?) ?? false,
        countdownSeconds: (m['countdownSeconds'] as int?) ?? 3,
        onboardingDone: (m['onboardingDone'] as bool?) ?? false,
      );

  int get enabledChannelCount =>
      (channelWhatsApp ? 1 : 0) +
      (channelTelegram ? 1 : 0) +
      (channelSms ? 1 : 0) +
      (channelEmail ? 1 : 0) +
      (channelShare ? 1 : 0);
}
