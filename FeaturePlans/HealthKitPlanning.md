# HealthKit planning

How FitTap records workouts with HealthKit, reads their numbers back, starts a workout from either device, and keeps sets in step between iPhone and Apple Watch while training. Agreed with Shota on 2026-11-25; steps 0–5 built the same day, untested on devices (status in §7). Apple facts behind these choices are in [Knowledge/iOSHealthKit/README.md](../Knowledge/iOSHealthKit/README.md) and [Knowledge/watchOS/README.md §3](../Knowledge/watchOS/README.md). What the user sees is decided in [FeaturePlanning.md](FeaturePlanning.md) §5, §6 and the cardio reference run. The project rules in [CLAUDE.md](../CLAUDE.md) win on scope.

---

## 1. Decisions

| # | Decision | Why |
|---|---|---|
| 1 | **Reading and live recording are separate pieces.** `HealthKitManager` answers questions about finished workouts; `LiveWorkoutManager` (iPhone) and `WatchWorkoutManager` (Watch) run the workout that's happening now. | They live differently: reads are short questions from many screens; a live workout is one long-running session that exists only while training. |
| 2 | **The Watch records when it can.** With a Watch, the Watch runs the real HealthKit workout session and mirrors it to the iPhone. Without one, the iPhone runs its own session. | The Watch has the full set of sensors. Apple's own advice is to start on the Watch and mirror to the phone. |
| 3 | **Two kinds of truth, one owner each.** The **iPhone's store owns the sets** (it saves them, as today). The **device recording the workout owns the HealthKit workout** (it saves the `HKWorkout`). The iPhone stores that workout's id in `WorkoutSession.healthKitWorkoutID`, which already exists. | Sets are FitTap data and live in SwiftData; heart rate and calories are HealthKit data and stay there. Numbers are read back through the id, never copied into our database. |
| 4 | **Live sync goes over the mirrored session, not WatchConnectivity.** Each change is a small message sent with `sendToRemoteWorkoutSession(data:)`. WatchConnectivity stays for everything outside a workout (the week, adding and removing workouts). | The mirrored channel exists exactly while a workout runs, is fast, and HealthKit buffers messages in order while an app is asleep. |
| 5 | **Shared ids during a live workout.** The iPhone sends the Watch its session (exercises and sets with their real ids) at the start, and again after any change to the list of exercises mid-workout (add, remove, reorder). From then on, messages name sets by id. | Today the Watch reports by position, which breaks as soon as the phone reorders or adds an exercise. |
| 6 | **Every message is applied on both sides; the last one to arrive wins.** No locking, no merging. | One person, two devices: tapping the same set on both within a second is rare, and the last tap is what they meant. |
| 7 | **The end-of-workout result stays as a fallback.** When the phone is out of range, the Watch keeps going alone and sends `WatchSessionResult` at the end, as today, now also carrying the HealthKit workout id. | Mirroring needs the phone nearby; a run with only the Watch must still be saved. |
| 8 | **Permission is asked on the first Start Workout**, not at launch. Everything works without it: the health numbers simply aren't shown. | FeaturePlanning §6 "design for denial". HealthKit never says whether reading was denied, so "no data" and "no permission" must look the same. |
| 9 | **Live numbers on the iPhone come from the Watch as messages.** The Watch sends heart rate and active calories every few seconds; the iPhone's header shows them. Phone-only, they come from the phone's own builder. | Matches Apple's sample, where the Watch sends statistics to the phone for display. |

---

## 2. The pieces

| Piece | Device | Job |
|---|---|---|
| `HealthKitManager` | iPhone, Factory singleton | Asks permission. Reads a finished workout by `healthKitWorkoutID`: duration, average and peak heart rate, active calories, heart-rate samples for the curve. Used by the finish card and the finished-workout screen. |
| `LiveWorkoutManager` | iPhone, Factory singleton | Sets the mirroring handler at every launch. Holds the mirrored session, or its own session when there's no Watch. Starts the Watch app. Sends and receives live messages, applies them to the session store, and publishes live heart rate and calories for the header. |
| `WatchWorkoutManager` | Watch, owned by the app like `WatchStore` | Runs the real session and its live builder, mirrors it to the iPhone, receives a start from the iPhone (`WKApplicationDelegate.handle(_ workoutConfiguration:)`), sends statistics and set changes, saves the `HKWorkout`. |
| `LiveWorkoutMessage` | shared, `Core/Watch/` | The messages of §4, as one `Codable` enum sent as JSON. |
| `WatchSyncManager` | iPhone, exists | Unchanged: the week, plan and remove requests, and the fallback result. |

Code lives in `FitTap/Core/Health/` (iPhone) and `FitTap Watch App/Core/` (Watch); shared message types in `FitTap/Core/Watch/`, added to the Watch target like the other shared files.

---

## 3. Flows

### Start on the iPhone
1. Start Workout starts the FitTap session (`sessionStore.start`), as today.
2. `LiveWorkoutManager` calls `startWatchApp(toHandle:)` with the workout's activity type.
3. The Watch app launches, starts recording and mirrors back.
4. The iPhone receives the mirrored session and sends the **snapshot** (§4). The Watch opens the session screen on it.
5. No mirrored session within a few seconds (no Watch, not worn, out of range): the iPhone starts its own session instead. ⚠️ How `startWatchApp` behaves with the Watch off the wrist, and how long to wait, needs testing on devices.

### Start on the Watch
1. Start Workout on the Watch starts recording and mirroring, and sends **start** with the planned session's id.
2. HealthKit wakes FitTap on the iPhone in the background (it has about 10 seconds). `LiveWorkoutManager` receives the mirrored session and the start message, starts the FitTap session, and sends the snapshot back.
3. The Watch swaps its own copy for the snapshot, keeping any sets already checked (matched by position, still safe because nothing could be edited yet).
4. The iPhone can't bring itself to the screen; a Live Activity shows the workout on the lock screen (step 6 of §7).

### During
- A set checked, failed or unchecked on either device → **set changed**. An exercise rated → **effort**. The other device applies it.
- Exercises added, removed or reordered on the iPhone → a new **snapshot**.
- The Watch sends **stats** every few seconds.
- Pause and resume sync by themselves through HealthKit.

### Finish or cancel
- Finish on either device → **finish**. The Watch ends the session and saves the `HKWorkout`, then sends its id with the finish confirmation; the iPhone marks the session done and stores the id. The finish card then reads the numbers through `HealthKitManager`. ⚠️ The saved workout may take a moment to reach the iPhone's Health database; the card shows a short waiting state.
- Cancel on either device → **cancel**. Both drop the session; the Watch discards its workout instead of saving it.
- Phone-only: the iPhone does what the Watch does above with its own session.

### Phone out of range
- The mirrored channel drops; the Watch keeps recording and logging alone.
- On finish it sends `WatchSessionResult` through WatchConnectivity, queued until the phone app runs, with the HealthKit workout id.
- If the channel comes back mid-workout, the iPhone sends a fresh snapshot and the Watch sends its current set states. ⚠️ Whether mirroring reconnects by itself needs testing.

---

## 4. Messages

One `Codable` enum, `LiveWorkoutMessage`, sent as JSON over the mirrored session.

| Message | Direction | Carries |
|---|---|---|
| `start` | Watch → iPhone | The planned session's id |
| `whichWorkout` | iPhone → Watch | Nothing. Asked when the phone takes over a mirrored session it knows nothing about; the Watch answers with `start`. Added 2026-11-25: the Watch's first `start` can arrive before the phone app, woken in the background, is listening |
| `sendWorkout` | Watch → iPhone | Nothing. The Watch, launched by the phone, asks every 2 seconds until the snapshot arrives (20 seconds, then it drops the recording). Added 2026-11-25: a snapshot sent while the link is still coming up is lost. For the same reason a Watch-started workout repeats `start` until the phone answers |
| `snapshot` | iPhone → Watch | Session id, name, colour, and exercises in order: id, name, whether it asks for effort, its effort, and sets (id, title such as "10 × 20", state) |
| `setChanged` | both ways | Set id, new state (open, done, failed) |
| `effort` | both ways | Exercise id, effort or none |
| `stats` | Watch → iPhone | Heart rate now, active calories so far |
| `finish` | both ways | End time |
| `saved` | Watch → iPhone | The id of the workout the Watch saved to Health |
| `cancel` | both ways | Nothing |

---

## 5. Setup and permissions

- HealthKit capability on both the iPhone and Watch targets; usage descriptions for reading and sharing.
- Watch: background mode `workout-processing`; check `WKCompanionAppBundleIdentifier`.
- Types: **share** workouts, heart rate, active energy; **read** the same.
- Activity type from the workout's type: strength → traditional strength training; running, cycling and so on → their own types; mixed → strength. ⚠️ Confirm the mapping table against `HKWorkoutActivityType` when building.
- Crash recovery: the Watch recovers its session through its application delegate; a phone-only session through `recoverActiveWorkoutSession` (Knowledge/iOSHealthKit §3).
- Mirroring and HealthKit sessions only work on real devices; simulators can't test this.

---

## 6. Not in this plan

- Sets as `HKWorkoutActivity` intervals, per-exercise heart rate, writing effort to HealthKit, importing Apple Workout app sessions, recovery context (FeaturePlanning §6). They build on this plan's pieces later.
- Heart-rate zones on the finish and history cards. Live zones on the run screen were built 2026-12-01 (FeaturePlanning cardio section): the Watch sends where the zones begin with its readings, and the iPhone works out the zone.
- Changing reps or weight on the Watch.

---

## 7. Build order

Each step works and ships on its own.

| Step | What | Status |
|---|---|---|
| 0 | Setup (§5) and the permission request on first Start Workout | built 2026-11-25 |
| 1 | `WatchWorkoutManager`: the existing Watch session screen records a real HealthKit workout; the fallback result carries its id; the iPhone stores it | built 2026-11-25 |
| 2 | `HealthKitManager`: reads a finished workout's numbers | built 2026-11-25; the summary card waits for its design |
| 3 | `LiveWorkoutManager`, phone-only: the iPhone records its own workout (AirPods or a strap for heart rate); live heart rate and calories | built 2026-11-25; shown in `WorkoutProgressCard`'s second row (heart rate, calories), hidden without a sensor |
| 4 | Mirroring: Watch-started workouts mirror to the iPhone; live messages for sets, effort, stats, finish and cancel | built 2026-11-25 |
| 5 | Start from the iPhone: `startWatchApp`, the snapshot, the fallback to phone-only after 15 seconds | built 2026-11-25 |
| 6 | Live Activity on the lock screen (needs a widget extension target); crash recovery on both devices | not started |
| 7 | The run screen (`CardioWorkoutSession`): a cardio workout records as an indoor run, walk or mixed cardio by its first exercise; the Watch's `stats` message also carries distance, speed and where Health's heart-rate zones begin; the iPhone works out the zone and shows the gauge; live time in each zone under the tiles, saved with the run and shown on the finished workout (2026-12-02); also saved with the run: distance in each zone (so speed per zone), the average heart rate, and a timeline of heart rate, speed and distance about every 10 s (2026-12-10, no UI yet) | built 2026-12-01; no run screen on the Watch yet |

**How it's wired (2026-11-25):** the iPhone's session screen calls `LiveWorkoutManager.begin` when it opens, and follows the stored session, so the Watch's taps show and the Watch finishing or ending the workout closes it. `LiveWorkoutManager` follows the same stored session and sends the Watch only what changed. The Watch's session screen reads `WatchWorkoutManager.workout`; Home shows it whenever one is running, whichever device started it. A workout started on the Watch doesn't open the iPhone's session screen by itself; opening it from Home shows the live state.

**Not tested:** nothing here has run on devices yet; HealthKit sessions and mirroring don't work in simulators.

---

## 8. Open questions

- What `startWatchApp` does when the Watch is off the wrist or locked, and how long the iPhone should wait before recording alone.
- Whether a mirrored session reconnects after the phone comes back into range.
- Whether the iPhone must start a Live Activity within its 10-second wake for mirroring to work, or only should.
- Whether AirPods Pro 3 heart rate reaches a third-party app's workout session on the iPhone.
- How quickly a workout saved on the Watch appears in the iPhone's Health database.
- Whether the iPhone app keeps running in the background during a mirrored workout, or is suspended until opened (it then catches up: HealthKit delivers the held messages in order). The Live Activity may be what keeps it awake.
- Debugging: both apps log to the Xcode console under the category "LiveWorkout".
