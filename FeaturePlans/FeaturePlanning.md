# Feature planning

Candidate features for FitTap, with what each does and why it exists. A working list, not a commitment. Scope and priorities answer to [CLAUDE.md](../CLAUDE.md). AI features live in [AIFeaturePlanning.md](AIFeaturePlanning.md).

Every feature is judged by the tap test: fewer taps than the competitor, or it isn't done.

## Standouts

The four things that set FitTap apart, chosen 2026-12-06 after a competitor review. They lead the marketing and the landing page, and get built before features that only match competitors. Only ones that work at launch go on the landing page.

| Standout | What it does | Why it stands out |
|---|---|---|
| **1. Plan your week on Home** | The training week is the Home screen: swipe a workout onto a day, see what's next. (§2 *Planned sessions*, §3 *Today card*.) | The big loggers (Strong, Fitbod, Hevy) don't open on a weekly plan; only small gym-only apps (SPLYT, RepDay) do. |
| **2. A week that fixes itself** | A missed planned workout gets one quiet card the next day: *"Missed Pull Day. Move it to today and Legs to Saturday?"* **[Move] [Skip it]**. One tap re-plans the rest of the week. Rules pick the new days (keep rest days, avoid the same muscle twice in a row); the model only phrases the card. | No competitor found combines a weekly planner with one-tap rescheduling. |
| **3. Just confirm** | Starting a workout pre-fills every set from history: last session's weight and reps, or a small step up when progression rules say so (§1 *Smart defaults*, AI plan *Progression*). Lift, tap ✓. The weight chips stay as the correction path. | Competitors add an AI to chat with; FitTap's AI removes taps. |
| **4. Gym, runs, MMA: one week** | Every activity type lives in the same plan, log and stats, so nudges and the week planner see the whole week ("ran hard yesterday, go easier on legs"). | Planner apps are almost all gym-only; running apps ignore the gym. |

Positioning line: *"Other apps added an AI to talk to. FitTap's AI just saves you taps."*

## Feature list

- **Logging:** tap-to-log chips · smart defaults from history · repeat last set · sensible increments · load modes · kg/lb · cardio and timed entries · bodyweight exercises · auto rest timer · quick notes
- **Workouts:** templates · start from template or empty · exercise catalog + custom exercises · search and recents · reorder and swap mid-session · session status · simple weekly schedule · workout growth milestones (idea) · AMRAP (built 2026-12-28) · supersets (planned)
- **Home:** today card · streak and consistency · last session glance · one nudge slot
- **Statistics:** per-exercise progress · auto PRs · volume and frequency per muscle · cardio trends · calendar · optional body weight log
- **Watch:** wrist logging · rest timer haptics · HKWorkoutSession recording · start from iPhone · mirrored session · live sync · effort rating · auto start/stop detection
- **HealthKit:** read workout metrics · write workouts · sets as workout activities · read body weight · permission on first use
- **Siri / App Intents:** core intents with App Shortcut phrases · indexed entities · `system.search` / `system.open` schemas · on-screen annotations · intent donations · dialog variants · intents testing
- **Later:** nutrition · widgets and Live Activities · iCloud sync · CSV export · plate calculator

---

## 1. Logging

The core of the app. Everything else exists to make this faster or to show what it produced.

| Feature | What it does | Why |
|---|---|---|
| **Tap-to-log sets** | For each exercise, the most-used weights and rep counts are shown as chips. One tap logs a set. Free-form entry is an escape hatch behind a second tap. | The canonical example in the constitution: 1 tap for 10 kg, not 3. |
| **Smart defaults from history** | The first chip row is pre-filled from the last session of the same exercise: same weight, same reps. | The app anticipates; the user confirms. |
| **Repeat last set** | One tap duplicates the previous set. | Most sets in a session are identical. |
| **Sensible increments** | ± buttons step by the right amount per equipment: 2.5 kg barbell, 2 kg dumbbell, one plate on a machine stack. | Faster than typing; matches what's physically in the gym. |
| **Load modes** | Weight is entered the way the user thinks about it: per side, per hand, machine stack, total. Stored normalized. (`LoadMode`, `LoadMath` exist.) | Removes the "do I count the bar?" question. |
| **Weight units** | kg / lb, per user, with correct rounding to real plates. (`WeightUnit` exists.) | Table stakes. |
| **Cardio and timed entries** | Duration, optional distance, optional count (rounds, laps). (`CardioEntry` exists.) | Running, rowing, MMA rounds, CrossFit WODs all fit one shape. |
| **Per-activity cardio metrics** | Predefined cardio exercises each carry their own metric shape: running = distance + time + pace, boxing = rounds × minutes per round, rowing = distance + intensity, and so on. The logging UI shows only that activity's fields. User-defined cardio activities maybe later. | "Rounds" on a run or "pace" on sparring is noise; each activity asks only what the user actually tracks. |
| **Bodyweight exercises** | Reps only, optional added weight. (`ExerciseKind.bodyweight`.) | Pull-ups and dips without a fake weight field. |
| **Cardio done check** | Cardio rows get the same check as sets (tap to log, hold to fail), so a finished run also gets the "How did it feel?" tab. Parked earlier; needed before cardio stats mean anything. | One tap closes a run the way it closes a set. |
| **Rest timer** | Starts automatically after a set is logged. Shows on Watch and Lock Screen / Live Activity. | Zero taps; the user never opens a stopwatch. |
| **Exercise difficulty tray** | When every set on an exercise card is marked done, a small tray slides down from *behind* the card (outside it, bottom corners matching the card's radius, top edge hidden under the card) asking **Easy · Medium · Hard**. One tap stores the rating on that exercise for this session and the tray tucks back. Optional: ignoring it is fine, and it retracts if the user adds another set. If any set carries a failure flag, "Hard" is preselected. The session's effort is derived from these, not asked separately (**Effort rating**, §5, decided 2026-11-26). | Fills the gap the failure flag can't: "no failures" doesn't separate *barely made it* from *easy*. "Easy" twice in a row is the clearest signal to go up in weight. One tap, only once per exercise. |
| **Quick notes** | Optional one-line note on a set or session ("left knee"). | Depth is opt-in; it's hidden until tapped. |

### Cardio reference: a real run (2026-10-31)

Shota's indoor run, recorded by Apple Watch in Apple's Workout app. It's the baseline for what a cardio session holds and what FitTap should show of it. Screenshots: [summary](References/Cardio/2026-10-31-indoor-run-summary.png), [splits](References/Cardio/2026-10-31-indoor-run-splits.png), [heart rate](References/Cardio/2026-10-31-indoor-run-heart-rate.png).

**What the Watch recorded**

| Group | Values |
|---|---|
| Session | Indoor Run, Tbilisi, 12:39–13:38, Apple Watch |
| Conditions | 17°, 65 % humidity |
| Totals | Workout time 0:59:15 · distance 7.50 km · active 607 kcal · total 712 kcal |
| Averages | Cadence 148 spm · pace 7'54"/km · heart rate 153 bpm |
| Effort | 7 / 10, "Hard" (user-rated on the Watch) |
| Splits, per km | 1: 8:35, 127 bpm · 2: 7:32, 150 · 3: 7:49, 159 · 4: 7:37, 156 · 5: 8:26, 154 (time, pace and HR per split) |
| Heart rate | Full curve, peak 182, 153 avg |
| Awards | Fastest 5K 00:36:46 · 5K Run · First Running Workout |

**What FitTap takes from it** (calm screens: no metric without a purpose)

- **The run card shows four numbers:** distance, time, pace, average heart rate. Everything else is one level down or not shown.
- **One level down (exercise detail):** splits and the heart-rate curve, for someone who wants them.
- **Not shown:** total calories, cadence, weather, humidity. They change no decision for our user.
- **Health numbers in a workout** (decided 2026-11-25; needs the HealthKit workout session on the Watch):
  - **During:** the session header always shows heart rate now and active calories so far. No tap to expand.
  - **After:** tapping a finished workout (Home → the workout screen for a done session) shows a summary card: duration, average heart rate with peak, **active calories**, and the heart-rate curve behind a tap. Strength adds progress vs last time; cardio adds distance and pace. Effort split (Easy / Medium / Hard per exercise) is a maybe.
  - **Active calories only:** total adds resting energy, which is a formula, not a measurement (§6).
  - **No Watch or no permission:** the heart-rate and calorie rows aren't shown at all.
  - **Heart-rate zones: in, for cardio** (decided 2026-12-01). A cardio workout opens the run screen: a heart-rate gauge with Health's five zones, plus active calories, speed, distance and time, all from the Watch. Nothing is typed during a run, and effort comes from the zones, not from a rating. Strength sessions don't show zones. Built for the treadmill run on iPhone; a Watch screen, outdoor runs and other cardio types come later.
- **Stats:** pace and distance over time per activity ("Cardio trends", §4). A **record day** when pace or distance beats the user's best; Apple's "Fastest 5K" is the same idea.
- **Effort:** Apple asks 1–10; FitTap asks Easy / Medium / Hard. Map in both directions when syncing: Easy 1–4, Medium 5–6, Hard 7–10, and Hard writes 7. ⚠️ Confirm the HealthKit effort-score API before building.

**How it gets in: zero taps**

- **Import first.** A run already recorded by Apple's Workout app is matched to a planned FitTap cardio session by time overlap, or added as a done session when nothing was planned ("Import native Workout app sessions", §6). Logging a run in FitTap should usually mean confirming what the Watch already has.
- **Manual entry stays the escape hatch:** distance and time from preset chips; pace is derived, never typed.

**What the model needs** (`CardioEntry` today: duration, speed, distance, count, started at)

- `averageHeartRate` and the HealthKit workout link (`WorkoutSession.healthKitWorkoutID` exists) so splits and the curve are read back, never stored.
- Indoor or outdoor; it changes how distance is trusted.
- Splits and the HR curve stay in HealthKit and are fetched on the detail screen.
- Store pace as derived from distance and time. Don't add a field for it.

## 2. Workouts and templates

| Feature | What it does | Why |
|---|---|---|
| **Workout templates** | Named workouts with an ordered exercise list, type (strength / cardio), color, primary and secondary muscle groups. (`WorkoutTemplate` exists.) | Starting a session is one tap on a template. |
| **Start from template or empty** | Tap a template to start, or start blank and add exercises as you go. | Covers planned and improvised sessions. |
| **Exercise catalog** | Seeded list with kind, equipment, muscle groups; user can add their own. (`ExerciseSeedCatalog`, `Exercise`.) | No typing exercise names mid-set. |
| **Exercise search and recents** | Recents first, then search. | Most people rotate 20 exercises. |
| **Reorder and swap mid-session** | Drag to reorder; swap an exercise if a machine is taken. | Gym reality. |
| **Session status** | Planned, done, missed. (`WorkoutSessionStatus` exists.) | Lets Home show "today" and the calendar show consistency. |
| **Planned sessions / simple schedule** | Assign templates to days of the week. Home shows what's next. | Defaults over configuration; no periodization editor. |
| **Missed-day reshuffle** | Standout 2: a missed planned session offers a one-tap move of it and the rest of the week. Shown at most once per missed session; ignoring it leaves it as missed. | The plan survives real life without the user redoing it. |
| **Workout growth milestones** *(idea, 2026-12-27, to discuss)* | When the user adds an exercise to a workout they already do (Chest Day goes from 5 exercises to 6), FitTap records it as a milestone: the workout grew, so they now fit more into one session or one hour. Open questions: where it shows (the workout's details, the finished-workout screen, Stats, a coach nudge), whether a swap or a removal counts, and whether the session time is compared ("6 exercises in 58 min, was 5 in 60"). Nothing built. | A kind of progress that weights and reps miss: more work in the same time. |
| **AMRAP and supersets** *(AMRAP built 2026-12-28; supersets planned)* | Two ways to group exercises, picked the same way: on Add Exercise, a mode picker pinned at the start of the chip row (the same expanding chip as the muscle pickers) with **Default**, **AMRAP** and **Superset** — Superset is listed as "soon" and can't be chosen until it is built; the "+" that creates a new exercise sits in the navigation bar, yellow; picks are numbered in tap order and the green button reads "Create AMRAP · 3" / "Create Superset · 2". **AMRAP** is one block: a time (10–30 min) and a round recipe of moves with reps (5 pull-ups, 10 push-ups, 15 squats; a move may carry a weight), set once when the workout is built. In the session: Start, a countdown, one big "+1 round" tap per round, or "Log without timer" with chips around last time's score. Its result is rounds only — no partial rounds for now. **Superset** is normal exercises tied together: sets alternate A1, B1, A2, B2, and each exercise keeps its own sets, history and rating, so Stats and the coach need nothing new. Leanings, not yet confirmed: AMRAP reps count toward muscle balance but stay off each exercise's progression chart; no cardio moves in a group in the first version. Leave room for EMOM and For Time later. Brief for the design agent: [docs/amrap-superset-design-brief.md](../docs/amrap-superset-design-brief.md). **Built 2026-12-28 (AMRAP, building only):** the AMRAP pill on Add Exercise (strength workouts; not while a workout is being done), numbered picks, "Create AMRAP · 3", and the AMRAP card in the workout editor — a time pill on the existing minutes picker, a reps and a weight pill per move (BW, BW + kg, or kg), ✕ per move, "+ Add move". Moves are exercises counted in reps; cardio and holds are left out of the list. **Built 2026-12-28 (AMRAP in a session):** the card shows the round, "Last: 7 rounds" and Start; Start turns it into a countdown with one big "+1 round", Undo, Pause and End early; when the clock runs out (or on End early, or "Log without timer") it shows the rounds between − and + with "Confirm 8 rounds"; confirmed, it reads "8 rounds", "+1 vs last time", a "Change" button, and the "How did it feel?" strip. The clock turns yellow in the last minute, with a haptic then and at the end, and the screen stays on while it runs. The count is saved as it goes, so leaving the screen keeps it. "Last" only compares the same AMRAP: same time, moves, reps and loads. Finishing the workout with a count still open keeps those rounds. **Not built:** a sound or a notification when time is up (nothing alerts with the phone locked or the app in the background), rounds in Stats, the Watch (it lists the block by name only), "Last" on the card in the workout editor, reordering moves inside a block, and supersets. | CrossFit-style work is in scope, and today it cannot be logged at all; supersets are how many people actually train. |

## 3. Home

| Feature | What it does | Why |
|---|---|---|
| **Today card** | Next planned workout, one tap to start. If a session is in progress, resume it. | The screen shows what matters now. |
| **Streak / consistency** | Weeks trained in a row, sessions this week vs. usual. | The one metric this user cares about. |
| **Last session glance** | One line: what, how long, any PR. | Closure without opening Statistics. |
| **One nudge slot** | At most one coach nudge (see AI plan). Empty when there's nothing to say. | Calm screen. |

## 4. Statistics

Depth is opt-in: the tab is a few summaries; everything else is one tap down.

| Feature | What it does | Why |
|---|---|---|
| **Per-exercise progress** | Best set, estimated 1RM trend, volume over time. Tap an exercise to see it. | The question "am I getting stronger?" |
| **Personal records** | Auto-detected PRs (weight, reps at weight, distance, time). Marked in the session, listed per exercise. | Motivation without configuration. |
| **Volume and frequency** | Sessions per week, sets per muscle group per week. | Surfaces imbalance; feeds the "same muscle repeatedly" nudge. |
| **Cardio trends** | Pace, distance, duration per activity over time. | Same question, for runners. |
| **Calendar view** | Month grid of done / missed / planned. | Consistency at a glance. |
| **Body weight log** (optional) | Weight over time, from HealthKit if available. | One number, only if the user wants it. |

## 5. Apple Watch

The Watch logs; the phone thinks. The companion app mirrors the current session.

**No creating or editing on the Watch** (decided 2026-11-23). Workouts and exercises are created and edited on the iPhone only: both need names and settings, which a screen that small makes slow. The Watch shows the week and logs. Picking something that already exists is allowed: an empty day, today or later, has an Add Workout button that lists the user's workouts, shows the tapped one's exercises, and plans it. A planned workout that hasn't been started can be swiped away.

| Feature | What it does | Why |
|---|---|---|
| **Watch logging** | Current exercise, the same weight/rep chips, one tap per set. Crown adjusts weight. **Built 2026-11-23, first version:** Start Workout opens a session, one page per exercise, tap a set to check it (hold for failed), Easy/Medium/Hard once all are done, Finish sends the result to the phone. Not yet: changing reps or weight on the Watch. | Phone stays in the bag. |
| **Rest timer on wrist** | Haptic when rest ends. | No looking at the phone. |
| **Workout session recording** | Starts an `HKWorkoutSession` with the right activity type so HR, calories and duration are recorded by watchOS. | Gets the health data for free, shows in Fitness rings. |
| **Start from iPhone** | **Tabled 2026-11-24:** it can only be done through HealthKit, so it waits until HealthKit work starts (capability on both apps, permission, a real `HKWorkoutSession` on the Watch, mirroring). "Start workout" on the phone launches the Watch app and starts the session there (`startWatchApp(toHandle:)`). Requires the FitTap Watch app installed. ⚠️ Whether the Watch must be worn and unlocked: verify on device. | The user starts where the phone already is; the Watch still records. |
| **Mirrored session** | The Watch session mirrors to the iPhone (`startMirroringToCompanionDevice`): both show the same live timer and HR; pause, resume, end work from either. Only one workout session runs at a time, so FitTap replaces Apple's Workout app for that session. | Log on whichever device is in hand. |
| **Live sync** | Sets logged on either device appear on the other within seconds. During a workout, sets travel as `Data` over the mirrored session (`sendToRemoteWorkoutSession(data:)`); outside a workout (history, templates, settings), via WatchConnectivity. Every tap is applied on both devices; the iPhone saves the sets, the recording device saves the HealthKit workout (decided 2026-11-25, [HealthKitPlanning.md](HealthKitPlanning.md)). Reference: [Knowledge/watchOS/README.md §3](../Knowledge/watchOS/README.md). | One source of truth. |
| **Effort rating** | **Decided 2026-11-26:** no separate question. A **strength** workout's effort is the average of its exercises' Easy / Medium / Hard ratings, scored Easy 3, Medium 6, Hard 8 and shown on Apple's 1–10 scale (bands 1–4 Easy, 5–6 Medium, 7–10 Hard); unrated exercises are skipped, and with none rated no effort shows. Heart rate is not used for strength: it lags behind short heavy sets and would call a hard session easy. **Cardio** (later): Apple's estimated effort score when the Watch provides one, else the user's rating. Writing the score to HealthKit's workout effort so Fitness and Training Load see it is still planned (⚠️ API not yet in Knowledge; WWDC24 "What's new in HealthKit"). Built 2026-11-26 as `WorkoutHeroItem.effortScore(of:)` on the workout details card; that card was replaced on 2026-12-10 by a summary strip and a timeline that shows each exercise's own rating, so the 1–10 score isn't shown or computed now. | Zero extra taps: the ratings already given per exercise. Feeds progression nudges. |
| **Auto start/stop detection** | Suggests starting a session when motion and HR look like training; suggests ending when they stop. (Rules first; model later; see AI plan.) | Removes the Start tap. |

## 6. HealthKit

How it's built: [HealthKitPlanning.md](HealthKitPlanning.md).

| Feature | What it does | Why |
|---|---|---|
| **Read workout metrics** | HR samples, HR zones, active calories, distance, duration from the Watch session, attached to the FitTap session. | Raw material for session interpretation and cardio stats. |
| **Write workouts** | Strength and cardio sessions written to HealthKit with exercise details where the API allows. | Appears in Fitness and other apps. |
| **Sets as workout activities** | Each logged set becomes an `HKWorkoutActivity` (same type as the workout) inside the session's `HKWorkout`, bounded by `SetEntry.loggedAt`; cardio blocks the same via `CardioEntry.startedAt` + `duration`. Exercise, weight and reps ride in activity metadata. Gaps between activities are the rest periods. Per-set and per-exercise HR come back free via `activity.statistics(for:)`. The link is `WorkoutSession.healthKitWorkoutID`. FitTap's store stays canonical; HealthKit is a projection, never a source for sets. ⚠️ Sets last seconds; per-set statistics need validation against HR sampling cadence — fall back to `HKWorkoutEvent` markers per exercise if too sparse. | The intervals pattern from [Knowledge/iOSHealthKit/README.md §2](../Knowledge/iOSHealthKit/README.md): per-set effort and rest with zero extra taps, and a well-formed workout for Fitness and other apps. |
| **Read body weight** | For the optional body weight log and for bodyweight-exercise load. | No manual entry. |
| **Permissions UX** | Asked on first relevant use, not at launch; the app works fully without HealthKit. | Design for denial. |
| **Import native Workout app sessions** | Reads `HKWorkout`s recorded by Apple's Workout app and matches them to FitTap sessions by time overlap. No FitTap Watch app needed. | Watch data on day one, before the Watch app exists. |
| **Per-exercise HR and calories** | Every FitTap set is timestamped, and so are HR and active-energy samples; slice samples by exercise time window. Segment events (double-tap markers) line up the same way. | Per-exercise effort with zero extra input. |
| **Session-window fallback** | No workout recorded on the Watch → sum all-day active-energy samples over the FitTap session's start/end. Label as estimate. | Something useful even when the user forgot to start a workout. |
| **Recovery context** | Read sleep stages, resting HR, HRV, HR recovery, VO2max, sleeping respiratory rate and wrist temperature. | Input for readiness and AI coaching later. |

### HealthKit findings (from device research)

- **What the Watch records per workout:** activity type, start/end, duration, active and total energy, distance, events (pause/resume, laps, segments), activities (multi-part sessions), metadata (indoor/outdoor, weather, elevation, METs), GPS route, effort score (user 1–10 + Watch estimate). Samples during the workout: HR every few seconds, energy, and running metrics (speed, cadence, power, stride length, ground contact time, vertical oscillation).
- **What it can't detect:** exercise identity, sets, reps, weight. That is FitTap's job.
- **Outside a workout,** active calories are still counted, but HR is sampled only every few minutes and nothing is attached to a session, so lifting is undercounted. Automatic workout detection covers cardio only (walk, run, elliptical, rower, bike, swim), never strength. → Recording a real workout during lifting is the accuracy win; later, FitTap's Start Workout should start one automatically.
- **Resting energy is a formula, not a measurement:** computed from the Health profile (age, sex, height, weight), written by the iPhone even with no Watch. Never build insights on it.
- **Read denial is invisible:** HealthKit never reveals whether read access was denied, so "no data" and "no permission" must render identically.

## 7. Siri, App Intents and Shortcuts

Every logging action becomes reachable without opening the app: Siri, Shortcuts, Spotlight, the Action button on Watch and iPhone, widgets. One intent layer feeds all of them. Reference: [Knowledge/iOSAI/GeneralKnowledge/AppleIntelligenceGroupLab.md](../Knowledge/iOSAI/GeneralKnowledge/AppleIntelligenceGroupLab.md).

| Feature | What it does | Why |
|---|---|---|
| **Core intents** | `StartWorkout(template)`, `LogSet(exercise, weight, reps)`, `RepeatLastSet`, `EndWorkout`, `StartRestTimer`. Each has an App Shortcut phrase ("Log a set", "Start push day"). | The zero-tap path: Action button, Siri, a Shortcut tile. Same intents drive the Watch complication and widgets. |
| **Entities** | `WorkoutTemplate`, `Exercise`, `WorkoutSession` as `AppEntity`, donated to the semantic index via `IndexedEntity`. | Siri can answer "when did I last do deadlifts?" and "how many workouts this week?" from indexed content, and open a session from Spotlight. |
| **Schemas** | No fitness domain exists, so adopt the generic `system.search` and `system.open`: Siri routes "find my leg day" into FitTap's search and opens the template. Timer schema for the rest timer. | Schemas are the only route into the new Siri AI; Apple supplies the phrases, confirmations and localization. |
| **On-screen context** | View annotations on the current session screen with the session and exercise entities. | "Log this again", "add 2.5 kilos" work on what's visible, no navigation. |
| **Intent donations** | Donate `LogSet` and `StartWorkout` as the user performs them in-app. | Siri learns habits: "start my workout" picks the template you use on Tuesdays. |
| **Dialog variants** | Full vs supporting dialog on each intent. | Verbose on AirPods and Watch (no screen), terse with a snippet on iPhone. |
| **Testing** | The App Intents testing framework in CI for intents, entity queries and Spotlight indexing. | The only way to keep Siri behaviour from silently breaking between OS betas. |

Not available on HomePod; existing App Shortcuts still work there. Spotlight retrieval is sandboxed to FitTap, so Siri never sees other apps' data, and vice versa.

## 8. Later / parked

| Feature | Notes |
|---|---|
| Nutrition & diet logging | Planned in the constitution; same logging model, same "tap the common thing" principle. Not before v1 logging is solid. |
| Widgets and Live Activities | Rest timer and today's workout. Cheap once the data model is stable. |
| iCloud sync | SwiftData + CloudKit. Required before Watch and iPhone can share data reliably. |
| Export | CSV of all sessions. The user owns their data. |
| Plate calculator | Tap a weight to see plates per side. |

**Explicitly not building** (constitution §5): coaching platform, social features, data console, periodization editors, RPE matrices, velocity tracking, macro micromanagement.
