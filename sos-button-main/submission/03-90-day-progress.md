# 90-Day Progress · SOS Button

> Required deliverable for the Unicorn from KG / Draper Hero Training data room.
> Format: factual, dated, evidence-linkable. Reviewers will check whether claims map to the codebase.

---

## Last 90 days · 2026-02-15 → 2026-05-15

### Product (Android MVP shipped)

**Core SOS engine**
- Built one-tap SOS flow with 3-second cancel countdown
- Implemented multi-channel fan-out: WhatsApp, Telegram, SMS, email pre-filled deep links; share-sheet covers every other messenger; direct 112 dial
- Payload auto-attaches Google Maps GPS link, battery level, ISO timestamp
- Centralized trigger flow (`lib/features/sos_trigger.dart`) reused by every entry point — single source of truth for what an SOS does

**Six trigger paths**
- Big red button on home (touch + countdown)
- **Native Android home-screen widget** (`SosWidgetProvider.kt`, layout + drawable + xml info)
- **Quick Settings tile** (`SosQsTile.kt`) — drag from notification shade
- Shake-to-trigger via `sensors_plus`
- Voice safe-word listener (custom keyword)
- "I'm home safe" check-in timer (5–120 min, persistent notification, auto-fires on miss)

**Reactions on trigger**
- Loud siren WAV (custom-generated via `tools/gen_siren.py`)
- Flashlight strobe (4 Hz)
- Vibration pattern
- Audio recording UI complete (package upstream broken, stubbed pending fix)

**Stealth mode**
- Full iOS-style calculator UI with real arithmetic
- Three secret-code paths: unlock code reveals app, panic code fires silent SOS, universal `0000` escape hatch
- Persisted state across kill + cold boot

**Localization**
- English / Russian / Kyrgyz fully translated
- Centralized strings file (`lib/core/strings.dart`); translation pipeline ready for Spanish / Portuguese / Arabic / Turkish

**Premium tier (UI complete, billing not yet wired)**
- Live location streaming with shareable link UI
- Date safety mode (input + auto-check-in + grace + auto-SOS)
- Rideshare guard (driver, plate, destination, pings, end-trip)
- Family Circle (up to 6 members, online indicator, invite flow)
- Paywall + `PremiumGate` widget; mock RevenueCat toggle in place

**Escape tools**
- Fake-call full-screen incoming-call UI for getting-out-of-here scenarios

**Native bridges**
- `MethodChannel` wiring between Flutter and Kotlin for widget + tile events (`native_bridge.dart` + `MainActivity.kt`)
- Intent-extras path for direct SOS launches from external surfaces

**Tooling**
- `tools/gen_icon.py` and `tools/gen_siren.py` for reproducible asset generation
- `build_apk.bat` one-click release build that drops `sos_button.apk` at project root

**Quality**
- Clean Riverpod architecture (`lib/core/providers.dart`); Hive persistence; clear `services/` separation
- `analysis_options.yaml` linter clean
- Repository public-ready

### Distribution
- Direct-distribution APK packaged and shared via Telegram / WhatsApp
- README written as a self-contained onboarding doc including sister-friendly demo path
- [N] installs to date via direct distribution

### Audience & validation
- [PLATFORM HANDLE / FOLLOWER COUNT]
- 1 local media mention: [PUBLICATION / DATE / LINK]
- [N] direct user conversations (friends, family, NGO contacts)

### Decisions made
- Chose Flutter over native — single codebase serves Android, iOS, future wearables
- Chose deep-link fan-out over proprietary backend — works offline-ish, no server cost until premium
- Chose freemium with free SOS — never paywall the actual life-saving feature
- Chose stealth mode (calculator disguise) as the differentiator US incumbents structurally cannot copy

---

## Next 90 days · 2026-05-15 → 2026-08-15

> Conditional milestones marked **[ACCELERATOR]** assume HTP selection.

### Weeks 1–2 (May 15–29) — Submission & launch prep
- ☐ Submit HTP application (this submission, deadline 2026-05-18 12:00 Bishkek)
- ☐ Cut a Play Store release candidate (signed AAB, store listing, screenshots, ASO keywords in EN/RU/KY)
- ☐ Privacy policy + terms of service hosted at sosbutton.app
- ☐ Record + publish 60s demo video; pin to all socials
- ☐ Reach 100 direct-distribution installs

### Weeks 3–5 (May 30 – Jun 19) — Public Play Store launch
- ☐ Internal testing → closed testing → production rollout
- ☐ TestFlight beta for iOS (codebase mostly portable; needs `Info.plist` permissions + signing)
- ☐ HTP Pitch Day (Jun 5) for finalists, if selected
- ☐ 500 MAU target

### Weeks 6–8 (Jun 20 – Jul 10) — Monetization activation
- ☐ Integrate RevenueCat; activate Premium tier behind real billing
- ☐ Price test: $4.99/mo vs $39/yr vs $79/yr-with-family
- ☐ First 50 paying subscribers
- ☐ Spanish + Portuguese + Arabic localization shipped (translation pipeline already exists)

### Weeks 9–12 (Jul 11 – Aug 14) — Partnerships & infra
- ☐ Replace mock live-tracking URL with Firebase Realtime Database backend
- ☐ Sign first NGO partnership for the survivor-program track ([NGO NAME])
- ☐ 1,000 MAU · $300 MRR · 50 active premium subscribers
- ☐ **[ACCELERATOR]** Begin 5-week Draper Hero Training (Oct 5 start) preparation: assign external advisor, line up SF-area mentor intros

### Stretch (if timing allows)
- ☐ Apple Watch companion app (tap-to-trigger from wrist)
- ☐ TFLite on-device scream detection prototype
- ☐ Pilot conversation with 1 regional rideshare or campus partner

### Success criteria for this 90-day window
| Metric | Floor | Target |
|---|---|---|
| Total installs | 500 | 2,500 |
| Monthly active users | 200 | 1,000 |
| Paying subscribers | 10 | 50 |
| MRR | $50 | $300 |
| Languages live | 3 | 6 |
| NGO partnerships | 0 | 1 |
| Press / influencer placements | 1 | 5 |

### What could go wrong, and our mitigation
| Risk | Likelihood | Mitigation |
|---|---|---|
| Play Store review rejects emergency-call dialer | Medium | Implement scoped permission flow + clear in-app warnings; have appeal letter ready |
| iOS port reveals platform-specific blockers (background voice listening) | Medium | Document delta as honest "Android-first" positioning; iOS is fast-follow |
| `record` package upstream stays broken | Low | Already stubbed; ship without audio recording v1, add when fixed |
| User-acquisition cost higher than projected on TikTok | High | Lean on organic + NGO partner channels first; defer paid acquisition until post-accelerator |
| HTP selection denied | — | Continue solo-funded launch; reapply or pivot to YC/Antler next batch |
