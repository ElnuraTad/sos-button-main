# SOS Button — Pitch Deck

> 13 slides. Designed for the HTP Silicon Valley application + the Pitch Day on 5 June 2026.
> Format: title + bullet content + speaker notes. Convert to Google Slides or .pptx — content is the source of truth.

---

## Slide 1 — Cover

**SOS Button**
*One tap. Help knows where you are.*

[FOUNDER NAME] · Founder & Engineer
Bishkek, Kyrgyzstan · sosbutton.app · [@HANDLE]

> Speaker notes: open warm, name the city. The accelerator is Kyrgyzstan-focused at the source but we are a global product — emphasize that in the next 30 seconds.

---

## Slide 2 — The Problem

**1 in 3 women globally will experience physical or sexual violence in her lifetime.** (WHO, 2024)

In our home market the numbers are worse:
- ~1 in 3 women in Kyrgyzstan report experiencing domestic violence (UN Women)
- An estimated 12,000+ women per year are taken in non-consensual *ala kachuu* (bride kidnapping)
- 83% of survivors never report to police — fear of retaliation, language barriers, social stigma

**Today, in the worst moment of someone's life, her phone is the wrong tool.**
She has to unlock it, find an app, type a message, share a location, hope the recipient sees it in time. Existing safety apps charge to send the SOS itself. Most don't speak Russian. None hide from an abuser sharing the device.

> Speaker notes: lead with the global stat to anchor scale, then bring it home. The "her phone is the wrong tool" line is the hook — let it sit.

---

## Slide 3 — The Solution

**One red button. Six ways to fire it. Forty-eight languages of help reach the people who love her.**

SOS Button is a free Android (and soon iOS) personal-safety app that, in under three seconds:

1. Captures her GPS, battery level, and timestamp
2. Sends a pre-filled SOS over **WhatsApp, Telegram, SMS, email, and any other messenger** on her phone — simultaneously
3. Can dial **112 / 911 / 102** directly
4. Optionally fires a loud siren and a strobing flashlight
5. Logs everything so contacts can re-share if she goes offline

She can fire from: the big red button, a home-screen widget, the Quick Settings tile, a shake of the phone, a voice safe-word ("pineapple"), or a missed safety check-in.

> Speaker notes: don't read the bullets — demo the three-second flow live on phone if possible. Show, don't tell.

---

## Slide 4 — Demo

*(Insert 4 phone-frame screenshots in a row, then a QR code to a 60s video.)*

1. The big red SOS button + 3-second cancel countdown
2. The send screen — pre-filled message across channels
3. **Stealth mode** — full calculator UI, real math works, secret code reveals the app
4. The home-screen widget + Quick Settings tile

QR → `sosbutton.app/demo` *(60-second demo video — see `04-demo-script.md`)*

> Speaker notes: stealth mode is the wow moment. Open the calculator on stage, type 911=, the app appears. Audible reaction guaranteed.

---

## Slide 5 — Why Now

**Three tailwinds converge in 2026:**

- **Smartphone safety is finally a category.** Apple's Emergency SOS (2022), Google's Personal Safety app (2023), and Pixel's Car Crash Detection have normalized the behavior. The market is *educated*.
- **Subscription safety is proven.** Life360 ($2.4B market cap) and Noonlight have demonstrated that families pay $5–10/month for peace of mind. ARR exists.
- **Emerging-market women's safety is unaddressed by US incumbents.** Life360 has no Russian. Noonlight only routes to US 911. The 1.4 billion women in Russian-, Turkic-, and Central-Asian-speaking countries are not the target customer of any meaningful safety app. We are.

> Speaker notes: this is the slide that convinces investors this isn't a 2010 idea. The 1.4B number is real and underserved.

---

## Slide 6 — Market

**TAM** Personal safety apps · $4.2B in 2025 → $11.3B by 2030 (Grand View Research, 12% CAGR)

**SAM** Women + parents-of-daughters in Russian-, Turkic-, Spanish-, Portuguese-, Arabic-speaking markets: ~480M smartphone owners

**SOM (3-year)** 1M MAU at 5% premium conversion @ $5.99/mo = **$3.6M ARR**

Adjacent: $90B global home-security market is moving mobile-first. Insurance and rideshare are signing safety-data partnerships (Uber + Noonlight, 2018).

> Speaker notes: anchor on TAM, defend with SAM, commit to SOM. Don't over-claim.

---

## Slide 7 — Product

**Built. Shipping. Android APK in your hands today.**

Free tier (live):
- One-tap SOS · 6 trigger paths (button, widget, tile, shake, voice, timer)
- Multi-channel fan-out · GPS + battery + timestamp
- Siren · flashlight strobe · fake-call escape · emergency call (112)
- **Stealth mode** — calculator disguise with panic and unlock codes
- Localized in **English, Russian, Kyrgyz** (translation pipeline ready)

Premium tier (UI complete, billing next):
- Live location streaming to a share link
- Date-safety auto-check-in mode
- Rideshare guard (driver, plate, route)
- Family Circle (up to 6 members)

**Stack:** Flutter 3.41 · Riverpod · Hive · native Kotlin for widget + Quick Settings tile · MethodChannel bridge.

> Speaker notes: this slide is your credibility. "Built. Shipping." in bold. Mention the native Android integrations — most cross-platform apps can't ship widgets.

---

## Slide 8 — Why We Win

|  | Noonlight | Life360 | bSafe | **SOS Button** |
|---|---|---|---|---|
| Free SOS send | ❌ paid | ❌ paid | ❌ paid | ✅ **free forever** |
| Russian / Kyrgyz | ❌ | ❌ | ❌ | ✅ |
| Stealth mode (abuser-proof) | ❌ | ❌ | ❌ | ✅ |
| Native home-screen widget | ❌ | ❌ | ❌ | ✅ |
| Voice safe-word | ❌ | ❌ | ❌ | ✅ |
| Works without proprietary backend | ❌ | ❌ | ❌ | ✅ (deep links to WhatsApp/Telegram) |

**Our moat:** the *free + multilingual + abuser-aware* combination is structurally hard for US incumbents to replicate without cannibalizing their paid US base.

> Speaker notes: don't bash competitors — frame as "addressing a customer they don't serve." Stealth mode is the line they cannot copy quickly because their brand assumes the user is the buyer.

---

## Slide 9 — Business Model

**Freemium B2C subscription · Apple App Store + Google Play.**

- **Free forever:** SOS send, GPS, multi-channel fan-out, siren, stealth — the *actually-saves-her-life* features. We never paywall safety.
- **Premium $4.99/mo or $39/yr:** Live location streaming, Date-safety mode, Rideshare guard, Family Circle (up to 6), priority server processing.
- **Survivor program (free):** Verified abuse-survivor accounts get premium free, funded by a 2% solidarity surcharge on annual plans.

**Unit economics (target year 2):** ARPU $14/yr · Gross margin 78% · Payback 2.1 months via TikTok + parent-Facebook · Net retention 92%.

**Future B2B:** universities, NGOs, rideshare platforms, insurance partners.

> Speaker notes: lead with the *we never paywall the SOS* line. It's both the right thing and a marketing weapon. Investors love clear unit economics — keep numbers simple, defensible.

---

## Slide 10 — Traction & Validation

**Product**
- Android APK shipped · [≈X] installs via direct distribution
- Fully working free tier including widget, tile, stealth, 3 languages
- Premium tier UI complete; billing integration scheduled for Q3 2026

**Audience**
- [HANDLE / FOLLOWER COUNT] on [PLATFORM]
- 1 local media mention: [PUBLICATION / DATE / LINK]
- [N] user conversations with women, parents, NGO contacts

**Endorsements / pilots in progress**
- Conversations with [LOCAL WOMEN'S RIGHTS NGO] for survivor program partnership
- [ANY OTHER INTRO / WAITLIST]

> Speaker notes: be honest about the numbers, then redirect to product depth. "Small audience, big artifact" is a respectable answer when the product is genuinely shipped.

---

## Slide 11 — Roadmap

**Next 90 days (Jun–Aug 2026)** — *funded by accelerator if selected*
- Public launch on Play Store · TestFlight beta for iOS
- Wire RevenueCat billing · turn on Premium tier
- Localize into Spanish, Portuguese, Arabic, Turkish (5 new markets)
- 1,000 MAU target · 50 paying subscribers

**Next 6 months**
- Firebase backend for live-tracking host (replaces mock URL)
- Onboard 3 NGO partners for verified survivor program
- 10,000 MAU · $5K MRR
- Apple Watch + Wear OS companion

**Next 12 months**
- 100,000 MAU · $50K MRR · raise seed round
- B2B pilot with a regional rideshare or campus partner
- AI scream-detection (on-device TFLite)

> Speaker notes: roadmap shows ambition and discipline. Each milestone has a number; investors trust numbers over adjectives.

---

## Slide 12 — Team

**[FOUNDER NAME]** — Founder, full-time
*[2–3 line bio: engineering background, prior projects, why you're the right person to build this. Add a portrait photo.]*

- Designed and built SOS Button solo: Flutter app, native Android Kotlin integrations, Python tooling for asset generation, full localization pipeline
- Speaks: English (proficient), Russian (native), Kyrgyz (native)
- [Education / prior role / open-source / GitHub link]

**Advisors / partners (in conversation)**
- [NAME], [ROLE] at [ORG] — domain
- [NAME], [ROLE] at [ORG] — distribution

**Why us:** technical depth to ship without a team, lived context of the problem market, conviction that women in our region cannot wait for a US incumbent to localize.

> Speaker notes: solo-technical-founder is a strength, not a weakness, *if* you frame it as velocity. Ship rate is the proof.

---

## Slide 13 — The Ask

**We are applying to both HTP Silicon Valley programs.**

What we will do with the program:
1. **Validate willingness-to-pay** at a $4.99 price point with US/Russian-speaking diaspora users — 200 paying subscribers by week 5
2. **Sign 2 NGO partnerships** in the US (NNEDV, RAINN) and 1 emerging-market partner for the survivor program
3. **Meet 5 mobile-safety-adjacent investors** to seed a $300K pre-seed round on accelerator-graduation week

What we offer HTP / Draper:
- A product already in the world — no slideware
- A founder who ships
- A category (women's safety) that maps cleanly to Draper's "heroic" thesis and to Silicon Valley's appetite for purposeful consumer apps
- A SAFE on 3% equity per the program terms

**One tap. Help knows where you are. Let's make that real for a billion women.**

> Speaker notes: close on the line from slide 1, not on the ask. Investors fund missions, not asks.

---

## Appendix — slides to keep on hand, not in the main deck

- A1. Technical architecture diagram (Flutter + native bridges + Hive + future Firebase)
- A2. Unit economics deep dive (CAC channel breakdown, retention cohort)
- A3. Regulatory: data handling, GDPR, no PII in transit
- A4. Founder timeline: when each major feature shipped (proves velocity)
- A5. Translation of one demo screen into all three current languages

---

## Production checklist (do before submission)

- [ ] Replace every `[BRACKET]` placeholder with real content
- [ ] Insert 4 real screenshots into Slide 4 (capture from running emulator — see `04-demo-script.md`)
- [ ] Record + upload 60-second demo video, generate QR code
- [ ] Choose a clean dark theme: black/charcoal background, red accent (#D32F2F or app's primary), white text, single sans-serif (Inter / SF Pro)
- [ ] Add page numbers + "SOS Button · 2026" footer
- [ ] PDF export + .pptx export — submit PDF, keep .pptx for live edits
