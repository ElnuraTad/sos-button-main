# Demo Video Script + Screenshot Shot List

> Two artifacts for the data room: a 60-second hero video (used on cover slide and socials) and a clean screenshot set (used in the deck + Play Store listing).

---

## 60-Second Hero Video

**Goal:** convince a reviewer in 60 seconds that the app is real, the safety flow works, and stealth mode is the unique weapon.

**Vibe:** calm, controlled, no music spike, no over-acting. The product does the talking. Black-bar cinematic 9:16 vertical so it works on TikTok, Reels, and embedded in the deck.

**Tools:**
- Screen-record from the running emulator with `scrcpy --record` (preferred — high fps, no watermark) or built-in Android Studio Logcat → Screen Record
- Edit in DaVinci Resolve (free) or CapCut

### Script

| Time | Visual | Voice-over (English; record RU version after) |
|---|---|---|
| 0:00–0:03 | Title card: black background, red **SOS Button** wordmark fades in | *(silence, let the wordmark land)* |
| 0:03–0:08 | Phone home screen, finger taps the **SOS Button widget** | "One in three women will face violence in her lifetime." |
| 0:08–0:14 | App opens, big red button, finger holds — 3-second countdown ticks | "When the worst happens, every second matters." |
| 0:14–0:22 | Send screen lights up: WhatsApp, Telegram, SMS, email tiles cascade; share-sheet appears; one tap fires them all | "SOS Button sends her location across every messenger on her phone. WhatsApp. Telegram. SMS. Email. Every contact. In one tap." |
| 0:22–0:28 | Map link previews in WhatsApp, battery + timestamp visible in the message | "Location. Battery. Time. Auto-attached." |
| 0:28–0:34 | Cut to calculator screen — user types `2 + 2 =`, gets `4`. Then types `911 =` — calculator dissolves into the SOS app | "And if her abuser shares her phone — the app hides as a calculator." |
| 0:34–0:42 | Show widget on home screen + Quick Settings tile being dragged from notification shade | "One tap from anywhere. The home screen widget. The Quick Settings tile. A shake. A voice command. A missed check-in." |
| 0:42–0:50 | Language switcher cycles English → Русский → Кыргызча; siren WAV plays under a flashlight strobe shot | "Three languages today. Six by August. Free forever." |
| 0:50–0:58 | Final card: app icon · sosbutton.app · "One tap. Help knows where you are." | "One tap. Help knows where you are." |
| 0:58–0:60 | Hold on final card | *(silence)* |

### Music
- Sparse, minor-key piano or atmospheric synth. Free options: Pixabay → "calm cinematic", or YouTube Audio Library → "Ambient · Calm". Volume −18 dB under voice-over. No drop, no swell, no rising tension.

### Voice-over
- Record in a closet with phone + AirPods Pro mic if no studio. Two takes per line, pick the calmer one.
- If you'd rather not voice it: use ElevenLabs free tier, voice "Rachel" or "Sarah", read at 0.95x speed.

### Captions
- Burn in English captions (TikTok/Reels mute auto-play). Generate via CapCut auto-captions, hand-correct.
- Export a second cut with Russian captions for RU-speaking audience.

---

## Screenshot Shot List

You need **8 production screenshots** — 4 for the pitch deck, 4 extra for Play Store / data room.

Capture on the running emulator (Medium Phone API 36.1 is fine; Pixel 8 cleaner for marketing). Use Android's three-button screenshot or `adb shell screencap`. Crop to phone frame using https://mockuphone.com (free) or Figma device frames.

| # | Screen | What to capture | Notes |
|---|---|---|---|
| 1 | **Big SOS button** | Home tab with red button + 3s countdown overlay mid-tick | Use stopwatch or screen-record then frame-grab at "2" |
| 2 | **Send screen** | Channel tiles visible: WhatsApp, Telegram, SMS, Email, Share, Call 112 | Show the pre-filled message preview if possible |
| 3 | **Stealth calculator** | Calculator with `911 =` typed but not pressed | Most striking image — leads the deck |
| 4 | **Home-screen widget** | Real Android launcher with the SOS widget placed | Use launcher screenshot, not in-app |
| 5 | **Quick Settings tile** | Notification shade pulled down, SOS tile visible among other tiles | Drag to top row first |
| 6 | **Date safety mode** | The input screen: person's name, place, plan, check-in interval | Premium tier — show the depth |
| 7 | **Family Circle** | Up to 6 member slots with online indicators | Premium tier — show the depth |
| 8 | **Localization** | Settings → language picker showing EN/RU/KY toggles | Proof of multilingual claim |

### Capture workflow

```powershell
# from the running emulator
adb exec-out screencap -p > screenshot_01.png
```

Then drop into mockuphone.com → Pixel 8 frame → export at 1080×2400.

### Asset folder

Put final assets in `submission/assets/`:
- `hero-video.mp4` (60s, 9:16, 1080×1920, H.264, <15 MB)
- `hero-video-thumbnail.png` (poster frame from 0:34 — the calculator-to-app dissolve)
- `screenshot-01-sos-button.png` through `screenshot-08-localization.png`
- `screenshots-strip.png` (composite of #1, #2, #3, #4 in a 4-wide strip for slide 4)
- `app-icon-1024.png` (already exists at `assets/app_icon.png`)
- `qr-demo.png` (QR code pointing to the hosted hero video URL)

---

## Optional: Live Pitch Day Demo Plan (5 June 2026)

If you make finalist, here's the 3-minute live demo plan:

1. **0:00–0:30 — Story.** "Last year a friend of mine [or anonymized stat] — and that is why I built this." Hook with a real moment.
2. **0:30–1:00 — Show the calculator.** Live-type `2+2=`, then `911=`. Audible "ah" from the room.
3. **1:00–1:30 — Fire the SOS.** Tap button → countdown → multi-channel send. Have a confederate phone on stage receive it.
4. **1:30–2:00 — Show the widget + Quick Settings tile.** Two more tap-to-trigger paths.
5. **2:00–2:30 — The numbers.** TAM, SAM, SOM, traction, the ask.
6. **2:30–3:00 — Close.** "One tap. Help knows where you are. Let's make that real for a billion women." Mic down.

**Rehearse 20 times.** Time it with a phone stopwatch. If you go over, cut the numbers slide, not the demo.
