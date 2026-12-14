# Marketing and posts planning

The marketing plan for FitTap and for Shota as a developer, run mainly through LinkedIn posts. A working plan, not finished copy and not a commitment: drafts get written when a post is due. [CLAUDE.md](../CLAUDE.md) still wins on what the app is.

Created 2026-12-08.

## Goals

One series serves two goals, from [README.md](../README.md):

| Goal | What a post does for it | Sign it's working |
|---|---|---|
| **The app** (README goal 5: a real product that makes money) | shows what FitTap does better: fewer taps, AI that removes taps, one week for gym, runs and MMA | App Store downloads from post links (App Store Connect campaign links, one per post) |
| **The developer** (README goals 1–4: AI/agent freelance clients, an AI-focused architect role) | shows how it was built: the agentic workflow, the AI features, the SwiftUI decisions | profile views, follows, DMs from people who could hire |

Every post links the App Store page once the app is live, so build-story posts market the app too.

## Angle

**One iOS developer, one app, built through an agentic workflow — and the app's own rule is "fewer taps."**

- **Product:** "tap your fitness." Logging costs the fewest taps possible; the app anticipates, the user confirms. AI removes taps; it isn't there to chat.
- **Developer:** the agent setup is a deliverable. Each post shows one real mechanism (constitution, skills, hooks, reviewer subagent, guides) with the reason it exists.

Voice: a working lead iOS developer showing real code and real mistakes. No hype. One point and one thing to show per post.

**Audience:** people who train but don't want to manage a database of their body (for the app); iOS developers, engineering leads, and people hiring for AI/agent work (for the developer).

## Phases

| Phase | When | What happens |
|---|---|---|
| **0. Build and bank** | now until the App Store release | No posting. Capture material as things are built, and grow the idea backlog. Draft the launch post and the first two build-story posts. |
| **1. Launch** | release week | Launch post: what FitTap is, the tap thesis, one screen recording, the App Store link. |
| **2. Build story** | weekly after launch | The three tracks below, mixed: never two of the same track in a row. Product posts return whenever a feature ships. |

## Tracks

Order inside each track is a suggestion. A post about a feature goes out only once that feature is in the live app.

### Product — what FitTap does

| Working title | The one point | What to show |
|---|---|---|
| **10 kg in one tap** (launch) | Typing `1`, `0`, Enter is three taps; tapping a `10` chip is one. Every flow is judged by the tap count. | Screen recording: a set logged with the weight chips, tap count on screen, next to keypad entry. |
| **Just confirm** | Standout 3: a workout starts with every set pre-filled from history; lift, tap ✓. | Screen recording: confirming sets one tap each. |
| **A week that fixes itself** | Standout 2: a missed workout gets one quiet card; one tap re-plans the week. | Screen recording of the card and the new week. |
| **Gym, runs, MMA: one week** | Standout 4: every activity type in one plan, log and stats. | Screenshot of a mixed week on Home. |

### Built with agents — how the app was made

| Working title | The one point | What to show |
|---|---|---|
| **My app has a constitution** | `CLAUDE.md` is the product spec the agents work to; a feature that conflicts with it is wrong by default. | Screenshot of CLAUDE.md §2–§4 (tap test, "density is a bug"). |
| **Rules the agent can't skip** | Skills teach how to build; hooks enforce what must never happen. | The `.claude/` tree (skills, hooks, `ios-reviewer`); one short hook and what it blocked. |
| **Agents write the code, so I write guides** | Without typing the code you lose the map; every system gets a plain-English guide. | One guide and the `Guides/README.md` index. |
| **A skill deviation is a bug** | When an agent breaks a skill, fix the skill or process, not the agent. | Before/after diff of the skill or hook that changed. |

### AI features

| Working title | The one point | What to show |
|---|---|---|
| **Rules decide, the model words** | Swift rules pick the weight and reps; the model only phrases the card, and a fixed text stands in when the model can't. | A suggestion card; `CoachEngine` decision → `CoachAI.card(for:)` with its `SuggestionWording` fallback. |
| **Watching the coach think** | Streaming structured output into SwiftUI, with the screen setting the pace instead of the stream. The cloud model fills a `@Generable` `BriefCopy`; `CoachAI` turns each `PartiallyGenerated` snapshot into a plain `Brief`; the screen model reveals it in reading order: the analysis written out, then each card building itself (name, then its text typed, then its tags, growing as it fills), then the user's Custom card whole. It looks the same whether the answer trickles in or lands in one piece. Idea from Apple's Foundation Models trip-planner sample, which binds the view to the snapshots directly. | **Screen recording** of the Coach analysis screen building: dots, text, cards A–C filling in, Custom card, button. Code: the `streamResponse(…, generating: BriefCopy.self)` loop in `CoachAI.brief(for:model:)`; `reveal()` and `fillIn(_:)` in `CoachAnalysisScreenModel`; `CoachOptionItem.filled(letters:showsTags:)`; the `.contentTransition(.opacity)` and `.transition(.opacity)` lines in `CoachOptionCard`. Side-by-side with Apple's sample view holding `Itinerary.PartiallyGenerated` makes the contrast. |
| **One door to the model** | Screens never touch a model session; swapping the model is a change in one function, `CoachCloudModel.makeSession`. | Diagram: screens → `CoachAI` → `LanguageModelSession` → on-device / cloud. |

Notes for **Watching the coach think**:
- Code: `FitTap/Coaching/CoachAI.swift`, `FitTap/Coaching/Brief/`, `FitTap/Modules/Stats/CoachAnalysis/`.
- Credit Apple's trip-planner sample by name and link it.
- Name the model the live app actually uses. Claude is a debug-only stand-in until the Private Cloud Compute entitlement arrives; don't post it as the shipping model.
- Good hook: the fallback. If the model fails mid-stream, Swift's own brief comes back, so the screen is never empty.

### SwiftUI decisions

Short, concrete posts on one decision each, picked from what was built. Candidates:

- The design system as its own Swift package, with semantic tokens instead of colours.
- Streamed text and cards easing in with `.blurReplace` instead of popping.
- The toolbar fade sized to the top safe area, not a fixed height.
- SwiftData for persistence, and why the app stays local-first.
- The Watch logging sets with live sync to the phone.

## Cadence

- Phase 0: no posts; keep the launch post and two build-story posts drafted.
- Phase 2: **one post a week** on a fixed weekday chosen at launch. Skipping a week is fine; bursts aren't the plan.
- Keep one post drafted ahead.
- After the first five build-story posts, look at which ones brought downloads or contacts, and re-weight the tracks.

## What to capture while building

Material is easiest to get the day the thing is built.

| Capture | When | Notes |
|---|---|---|
| **Screen recordings** | a screen or flow first works | Same simulator device and Dark mode every time; under ~20 s each. |
| **Before/after** | a screen is redesigned or a flow loses a tap | Keep the "before"; it's the post. |
| **Tap counts** | every logging flow | FitTap vs. the obvious alternative. |
| **Code snippets** | the code is final | The 10–20 lines that carry the idea. |
| **Agent-setup moments** | a hook blocks something, a skill gets fixed, a deviation is found | Screenshot the block or diff, one line on why. |
| **Debug console lines** | an AI feature runs | e.g. the `[cloud brief]` lines: first words, number check, slot check. |
| **Numbers** | monthly | Rule text vs. Swift lines (size budget in [AgentSystemPlanning.md](../FeaturePlans/AgentSystemPlanning.md)), skills, hooks, guides. |

Captures stay out of git; a dated folder per post on disk is enough.

**Never in a capture:** API keys, `Config/Secrets.xcconfig`, the `ClaudeAPIKey` Info.plist value, real personal health data. Use seed data ([SeedHistory.md](../FeaturePlans/SeedHistory.md)) for anything on screen.

## Idea backlog

Post ideas offered by agents during work (see CLAUDE.md §6, *Offer post ideas*) and accepted by Shota. One line each: date, track, working title, what to capture.

- 2026-12-08 · AI features · *Watching the coach think* · screen recording of the Coach analysis brief streaming in.
- 2026-12-09 · AI features · *Watching the coach think* (same post, now built) · the cards fill themselves in: name, typed text, tags. Capture the screen recording now, plus `reveal()` / `fillIn(_:)` as the code snippet.
