# SOS Button

Personal-safety panic-button app. One tap sends your location and an SOS message
to your trusted contacts, with a deep set of free triggers, premium safety
modes, and abuse-survivor stealth tooling.

Built with Flutter. Android-ready now (`sos_button.apk`), iOS share the same
codebase.

---

## Features

### Free tier (everything below is shipped)

**Sending an SOS:**
- One-tap big red SOS button with **3-second cancel countdown**
- **Native home-screen widget** — tap from any home screen
- **Quick Settings tile** — drag from notification shade, tap to fire
- **Shake-to-trigger** — shake phone hard
- **Voice safe-word** — say a custom keyword ("pineapple"), app fires SOS
- **"I'm home safe" check-in timer** (5–120 min) with persistent
  notification; missing the deadline auto-fires SOS

**Channel fan-out:**
- WhatsApp, Telegram, SMS, Email — all pre-filled deep links
- Native share sheet — covers every other messaging app
- Direct emergency call (defaults to **112**)

**Auto-attached to message:**
- GPS as Google Maps link
- Battery level
- Timestamp

**Reactions on trigger (optional):**
- **Siren** — loud alarm tone (custom-generated WAV)
- **Flashlight strobe** — camera light flashes 4×/sec
- Audio recording (UI ready; package upstream temporarily broken — stubbed)

**Escape tools:**
- **Fake call** — full-screen incoming-call UI to give you an out

**Localization:**
- 🇬🇧 English / 🇷🇺 Русский / 🇰🇬 Кыргызча

### Premium tier (UI complete; subscription mocked locally)

Tap **"Unlock for demo"** in the paywall to flip the in-app premium flag and
explore the gated features. Real RevenueCat / Play Billing integration is the
next step.

- **Live location tracking** — start a tracking session, get a shareable link
  (`https://sosbutton.app/track/XXX-YYY-ZZZ`), GPS pings every 5 seconds. UI
  fully functional; the host backend is a mock URL until Firebase lands.
- **Date safety mode** — input person's name, place, and plan; auto check-in
  every N minutes; missed check-in → 30 second grace → auto-SOS.
- **Rideshare guard** — paste driver, plate, destination; monitor with
  pings; share trip details; end trip when arrived.
- **Family Circle** — up to 6 members, online indicator, invite flow (UI
  mocked with two demo members).

### Stealth mode (abuse-survivor toolkit)

When **Stealth mode** is on, the app boots into a **fully-functional
calculator UI**. Real iOS-style calculator, math actually works.

Three secret codes:

| Type on calculator | Effect |
|---|---|
| Your **unlock code** + `=` | Reveals the SOS app normally |
| Your **panic code** + `=` | Silently fires SOS, calculator stays on screen |
| `0000` + `=` (universal) | Disables stealth mode + opens SOS app — escape hatch if you forget your custom code |

Defaults: unlock `911`, panic `112`. Editable in settings.

---

## Project layout

```
lib/
├── core/
│   ├── theme.dart           # dark-red Material 3 theme
│   ├── strings.dart         # 3-language i18n (EN/RU/KY)
│   └── providers.dart       # Riverpod providers
├── data/models/
│   ├── contact.dart
│   └── app_settings.dart
├── services/
│   ├── storage_service.dart       # Hive
│   ├── location_service.dart      # Geolocator
│   ├── messaging_service.dart     # Deep links + share
│   ├── shake_service.dart         # Accelerometer-based
│   ├── audio_recorder_service.dart   # ⚠️ stubbed (upstream package broken)
│   ├── siren_service.dart         # WAV playback + flashlight strobe
│   ├── notifications_service.dart # flutter_local_notifications
│   ├── battery_service.dart
│   ├── native_bridge.dart         # MethodChannel for widget/QS tile
│   └── sos_service.dart           # Builds the SOS payload
├── features/
│   ├── onboarding/                # 3-step first-run flow
│   ├── home/                      # SOS button + tools rows
│   ├── send/                      # Channel fan-out + side-effects
│   ├── safe_timer/                # Walk-Me-Home check-in
│   ├── voice/                     # Voice safe-word listener
│   ├── fake_call/                 # Decoy incoming call
│   ├── stealth/                   # Calculator disguise
│   ├── premium/                   # Paywall + PremiumGate widget
│   ├── live_track/                # Live location stream (mocked)
│   ├── date_safety/               # Date safety mode
│   ├── rideshare/                 # Rideshare guard
│   ├── family/                    # Family Circle (mocked)
│   ├── contacts/                  # Add/edit contact bottom sheet
│   ├── settings/                  # All settings + contact mgmt
│   └── sos_trigger.dart           # Shared trigger flow + countdown
└── main.dart

android/app/src/main/
├── kotlin/.../
│   ├── MainActivity.kt            # MethodChannel + intent extras
│   ├── SosWidgetProvider.kt       # AppWidgetProvider (home widget)
│   └── SosQsTile.kt               # TileService (Quick Settings tile)
└── res/
    ├── layout/sos_widget_layout.xml
    ├── drawable/sos_widget_bg.xml
    └── xml/sos_widget_info.xml

tools/
├── gen_icon.py    # generates assets/app_icon.png + foreground
└── gen_siren.py   # generates assets/siren.wav

assets/
├── app_icon.png             # 1024×1024
├── app_icon_foreground.png  # adaptive-icon foreground
└── siren.wav                # 4-second alarm tone (looped)
```

---

## Setup on a new machine

1. **Flutter SDK** ≥ 3.41 — https://docs.flutter.dev/get-started/install
2. **Android Studio** (provides Android SDK + cmdline-tools). Open it once,
   accept the SDK licenses, then:
   ```bash
   flutter doctor --android-licenses
   ```
3. Verify everything is green:
   ```bash
   flutter doctor
   ```
4. From the project folder:
   ```bash
   flutter pub get
   flutter run            # dev with hot-reload, on a connected device
   ```

## Building a release APK

Either:
```bash
flutter build apk --release
# Lands at: build/app/outputs/flutter-apk/app-release.apk
```

Or just double-click `build_apk.bat` — it builds and copies the APK to
`sos_button.apk` at the project root for easy sharing.

To regenerate the icon or siren after a tweak:
```bash
python tools/gen_icon.py
python tools/gen_siren.py
flutter pub run flutter_launcher_icons
```

---

## Sending the APK to a phone

1. Send `sos_button.apk` (any way — Telegram, WhatsApp, USB).
2. On the phone: open the file, allow "install from unknown sources" once,
   tap install.
3. Done.

---

## Sister-friendly demo path

1. Open the app — language picker, pick English/Russian/Kyrgyz.
2. Grant location permission.
3. Add yourself as a contact (so the demo doesn't message anyone real).
4. Tap the big SOS button → countdown → Send screen.
5. Each channel pre-fills the message but lets you cancel before sending.
6. Tap the gear icon → enable Premium ("Unlock for demo") to explore live
   tracking, date safety, rideshare guard, Family Circle.
7. Try Stealth mode: settings → Stealth → toggle on → kill and reopen the
   app. You'll see a calculator. Type `911=` to come back. Type `0000=`
   if you ever forget your unlock code.
8. Add the **SOS Button** widget to your home screen.
9. Pull down the Quick Settings shade and add the **SOS** tile.

---

## What's not in this build (and why)

| Item | Reason | Plan |
|---|---|---|
| **Real audio recording** | `record` package upstream has a broken cross-version chain (5.2.1 ↔ platform_interface 1.5.0 ↔ record_linux 0.7.2) | Re-enable when the maintainer ships a coherent release. Code stub is in place. |
| **Real Firebase backend** for live tracking | Needs a Firebase project + `google-services.json` | Phase 4. Have a service-stub design ready. |
| **Real subscription billing** | Needs RevenueCat account + Play Console product setup | Phase 4. Paywall UI already routes through a single boolean — swap in `RevenueCat.isPremium`. |
| **Real Twilio silent send** | Needs Twilio account + Cloud Functions | Phase 4. |
| **iOS build** | Needs a Mac + Apple developer account | Same codebase, mostly works as-is — needs `Info.plist` permissions and Apple's signing. |
| **AI scream detection** | Needs an on-device TFLite model | Roadmap. |
| **Bluetooth mesh / 24/7 dispatch** | Big externalities | Roadmap. |

---

## Disclaimer

SOS Button supplements but does not replace official emergency services. In a
real emergency, call **112** (or your local equivalent) directly.
