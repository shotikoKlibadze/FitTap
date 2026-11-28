# FitTap Website — Design Brief

Prompt for the design agent. You already know the app; this tells you what the website is for, what pages it needs, what goes on each, and what it must not do.

---

## 1. Purpose

Design the public website for **FitTap**, an iOS app for logging workouts in as few taps as possible. The site has three jobs, in this order:

1. **Convince a visitor in 10 seconds** that this is the workout logger for them, and send them to the App Store.
2. **Show how the app works** — the tap-to-log loop, the week plan, the difficulty rating, the progress charts — so nobody downloads it and is surprised.
3. **Satisfy Apple's submission requirements**: a public **Support** page and a **Privacy Policy** page, both reachable by their own URL.

Audience: the person who trains consistently but is *not* a data nerd — "I care about my fitness, but NOT THAT MUCH." They've tried Strong/Hevy-style apps and found them too dense. The site must feel like relief, not another dashboard.

## 2. Site map

Keep it to **one landing page plus three utility pages**. No blog, no features-per-page sprawl, no community section.

| Route | Purpose |
|---|---|
| `/` | The landing page (everything below). |
| `/support` | Required by Apple. How to reach us (email + a short FAQ). |
| `/privacy` | Required by Apple. Plain-English privacy policy. |
| `/press` | Optional, small: icon, screenshots, one-paragraph description, a zip of assets. |

Navigation: a slim top bar with the logo, anchor links to **How it works · Features · Download**, and the Support/Privacy links in the footer only. The App Store button appears in the nav bar on scroll.

## 3. Landing page — sections, in order

### 3.1 Hero
- Headline: **"Tap your fitness."** (the app's own onboarding line — reuse it).
- Subline: "Log a real workout in a few taps. No typing, no spreadsheets — just what you lifted and how it felt."
- One primary CTA: the official **Download on the App Store** badge. Nothing else competes with it.
- Visual: a single iPhone showing the **workout session screen** — the exercise cards with the round check buttons, the live heart rate in the progress card, and the moving marbled background. This screen *is* the product; lead with it.
- Also show the Apple Watch next to the phone, small — it's a real differentiator (the Watch app exists) but secondary.

### 3.2 The problem (short)
One line, no section header: *"Most workout apps turn you into your own database administrator."* Then a 3-word contrast: **Fewer taps. Calmer screens. Real progress.**

### 3.3 How it works — three steps
Three horizontal panels, each with a phone screenshot and ≤2 lines of copy. These map exactly to the in-app onboarding, so screenshots exist:
1. **Plan your week.** Drop a workout on a day from the Home week strip.
2. **Check sets as you go.** Tap the ring to finish a set; hold it to mark a miss. Previous session shown right there.
3. **Say how it felt.** Easy · Medium · Hard, one tap, and the card tucks it away.

### 3.4 Features — four, not twelve
Each feature gets a card: a title, two lines, one screenshot or crop. Only features that are **built**:

| Feature | What to show / say |
|---|---|
| **Weight the way you think about it** | "20 kg per side", "per hand", "stack 7" — the app does the math. Show a set row with the "kg /side" label. |
| **See what moves** | The per-exercise bar chart: solid green bars for clean sessions, hollow red for a miss, the personal-best line in blue. Caption: "The chart tells you when to go up." |
| **A coach that reads the room** | The AI suggestion card (gold "AI" accent). Copy: "Simple rules, worded by on-device Apple Intelligence. Nothing leaves your phone." Keep it understated — this is a nudge, not a coaching platform. |
| **Apple Watch, heart rate, calories** | The Watch session screen + the session hero card (duration, avg/peak HR, active calories, 1–10 effort bar). "Start on your wrist or your phone; the other follows." |

### 3.5 Screens gallery
A horizontal, swipeable row of 5–6 phone screenshots with one-line captions: Home week strip · Workouts grid · Session · Statistics · Exercise progress · Workout details. Dark mode screenshots by default (the app is dark-first).

### 3.6 Who it's for
A calm, confident paragraph — 3 sentences max — ending on the line **"I care about my fitness, but not that much."** This is the brand's honest promise; give it room and typographic weight.

### 3.7 Privacy as a feature
One short strip: "Your workouts live on your iPhone. HealthKit data is read with your permission and never leaves the device. No account, no ads, no tracking." Link to `/privacy`.

### 3.8 Download (closing CTA)
Big App Store badge, the app icon, and a QR code for desktop visitors. Optionally one line: "Requires iOS 27 or later."

### 3.9 Footer
Logo · Support · Privacy · Press · © year. Nothing else.

## 4. Visual direction — match the app, don't reinvent it

Use the app's own tokens so the site and the app feel like one product:

- **Dark-first.** Page background `rgb(18,18,18)`, cards `rgb(28,28,30)`; text off-white (gray 0.88) and secondary white @ 42%. Provide a light theme that follows the visitor's system setting: background `rgb(242,242,247)`, cards white.
- **Brand green** `rgb(47,90,70)` for primary buttons (the icon's fill), `rgb(111,164,135)` for checks/selection accents. Red `rgb(192,86,91)` only for the "failed set" meaning. Blue `rgb(120,166,222)` only for personal bests. Gold `rgb(212,175,55)` only for the AI/coach feature. **Never use these colors decoratively** — on the site, as in the app, each color means one thing.
- **Typography:** the system font stack (SF Pro on Apple devices, `-apple-system, system-ui` fallback). Large, quiet headlines; generous whitespace. Numbers are the heroes — when a screenshot shows "22.5 kg × 6", let it be big.
- **Signature motion:** the app has a slowly moving marbled mesh background on the session screen and an animated mesh-gradient "Start Workout" pill. Bring **one** of these to the site as the hero background (subtle, slow, respects `prefers-reduced-motion`). Don't scatter animation elsewhere.
- **Device frames:** real iPhone and Apple Watch frames, screenshots in dark mode, no tilted-3D mockup clichés.
- **Tone:** the page should feel like the app — calm, few elements, one thing per section. If a section feels empty, that's correct.

## 5. Utility pages

**/support** — one screen: "Need help?" with a mailto link, then a 5-question FAQ (Does it need a Watch? Does it work offline? Where is my data stored? How do I delete my data? Which iOS version?). A line about how to report a bug.

**/privacy** — plain English, headed sections: What we collect (nothing on a server; everything is on-device), HealthKit (read HR/energy/workouts with permission, written workouts, never shared), Apple Intelligence (runs on device / Private Cloud Compute per Apple's policy — no FitTap server sees it), Analytics (none, or name the tool if added later), Deletion (delete the app = delete the data), Contact. Keep it readable at phone width.

**/press** — app icon at several sizes, 6 screenshots, the one-paragraph description, the tagline, a contact email. All as a downloadable zip too.

## 6. Technical requirements for the build

- Fully responsive; **design mobile-first** — most visitors arrive from a phone.
- Add the **Smart App Banner** meta tag (`apple-itunes-app`) so iOS Safari shows the native install banner.
- Use Apple's official App Store badge artwork and follow its clear-space rules; link with the App Store URL.
- Open Graph / Twitter card image: the hero phone on the dark background with the tagline.
- Static site, no framework required; fast; semantic HTML; accessible contrast (the dark palette passes, verify light).
- Light/dark via `prefers-color-scheme`.

## 7. Do not

- Don't advertise anything unbuilt: **no rest timer, no kg/lb switch, no deep AI analysis, no nutrition, no social features, no templates marketplace.** If in doubt, leave it out.
- No stock photos of athletes, no gym-floor hero imagery, no "crush your goals" energy. This is not a Nike page.
- No pricing section (there is none yet). No testimonials section until real ones exist — do not design placeholder quotes.
- No feature grid with 12 icons. Four features, each earned.
- No chatbots, pop-ups, newsletter modals, cookie banners (there are no cookies to consent to).

## 8. Deliverables

1. Desktop (1440) and mobile (390) designs of the landing page, dark and light.
2. The three utility pages, mobile and desktop.
3. A short notes file: which screenshots are needed from the app (screen + state + mode), so they can be captured from the real build rather than mocked.
