import FactoryKit
import SwiftUI
import WatchConnectivity

/// Keeps the Watch's copy of the week current: whenever the sessions, the
/// workouts or the exercises change, this week's and next week's workouts
/// and the user's workout list go to the Watch as the latest application
/// context (WatchConnectivity keeps only the newest one and delivers it when
/// the Watch app next runs). It also takes what the Watch sends back: a
/// request to plan a workout or remove a planned one, and a workout done on
/// the Watch to save. One instance for the app (see
/// `Container.watchSyncManager`).
@MainActor
final class WatchSyncManager: NSObject {
    @Injected(\.workoutSessionStore) private var sessionStore
    @Injected(\.workoutStore) private var workoutStore
    @Injected(\.exerciseStore) private var exerciseStore

    private var isStarted = false

    /// Activates the connection and starts following the sessions, the
    /// workouts and the exercises. Safe to call more than once.
    func start() {
        guard !isStarted, WCSession.isSupported() else { return }
        isStarted = true
        WCSession.default.delegate = self
        WCSession.default.activate()
        let sessionStore = sessionStore
        let workoutStore = workoutStore
        let exerciseStore = exerciseStore
        Task { [weak self] in
            // Reading every store follows them all: a change to any sends again.
            let changes = Observations { @MainActor in
                _ = sessionStore.sessions
                _ = workoutStore.templates
                _ = exerciseStore.exercises
            }
            for await _ in changes {
                self?.send()
            }
        }
    }

    private func send() {
        let connection = WCSession.default
        guard connection.activationState == .activated, connection.isPaired, connection.isWatchAppInstalled else { return }
        let week = Self.week(from: sessionStore.sessions, templates: workoutStore.templates, exercises: exerciseStore.exercises)
        guard let data = try? JSONEncoder().encode(week) else { return }
        try? connection.updateApplicationContext([WatchWeek.contextKey: data, WatchWeek.sentAtKey: Date.now])
    }

    /// Puts the workout the Watch asked for on its day, as planning it on
    /// the phone does. A request already carried out, for a workout since
    /// deleted, or for a day that has passed is ignored.
    private func plan(_ request: WatchPlanRequest) {
        let today = WeekCalendar.calendar.startOfDay(for: .now)
        guard
            sessionStore.session(id: request.sessionID) == nil,
            let template = workoutStore.template(id: request.templateID),
            request.day >= today
        else { return }
        sessionStore.add(WorkoutSession(id: request.sessionID, workout: template, scheduledFor: request.day, followsWorkout: true))
    }

    /// Takes a planned workout off its day, as deleting it on the phone
    /// does. Only a session that hasn't been started goes: a request for one
    /// that's under way, done, missed or already gone is ignored, so the
    /// Watch can never delete something that was logged.
    private func remove(_ request: WatchRemoveRequest) {
        guard
            let session = sessionStore.session(id: request.sessionID),
            session.status == .planned,
            session.startedAt == nil
        else { return }
        sessionStore.remove(id: request.sessionID)
    }

    /// Saves a workout done on the Watch, as working through it on the
    /// phone does: the session is started, each set takes what the Watch
    /// reported (done, failed or untouched), each exercise its effort, and
    /// the session is stamped finished. A result for a session that's gone
    /// or already finished is ignored, so one arriving twice saves once,
    /// except that it can bring the Health workout's id a live finish
    /// didn't (`LiveWorkoutManager`).
    ///
    /// > Important: Starting gives the session its own copy of the workout
    /// > with fresh ids, in the same order. That's why the result is read by
    /// > position, and why the copy returned by `start` is the one edited.
    private func finish(_ result: WatchSessionResult) {
        guard let planned = sessionStore.session(id: result.sessionID) else { return }
        guard planned.endedAt == nil else {
            guard planned.healthKitWorkoutID == nil, let id = result.healthKitWorkoutID else { return }
            var finished = planned
            finished.healthKitWorkoutID = id
            sessionStore.update(finished)
            return
        }
        guard var session = planned.startedAt == nil ? sessionStore.start(id: result.sessionID) : planned else { return }
        session.startedAt = result.startedAt
        let exerciseOrder = session.workout.exercises.indices.sorted {
            session.workout.exercises[$0].order < session.workout.exercises[$1].order
        }
        for (position, index) in exerciseOrder.enumerated() where position < result.exercises.count {
            let logged = result.exercises[position]
            let sets = session.workout.exercises[index].sets
            let setOrder = sets.indices.sorted { sets[$0].order < sets[$1].order }
            for (setPosition, setIndex) in setOrder.enumerated() where setPosition < logged.sets.count {
                let state = logged.sets[setPosition]
                session.workout.exercises[index].sets[setIndex].loggedAt = state == .open ? nil : result.endedAt
                session.workout.exercises[index].sets[setIndex].failed = state == .failed
            }
            session.workout.exercises[index].effort = logged.effort.flatMap(Effort.init(rawValue:))
        }
        session.endedAt = result.endedAt
        session.healthKitWorkoutID = result.healthKitWorkoutID
        sessionStore.update(session)
    }

    /// This week's and next week's sessions and every workout, formatted for
    /// the Watch.
    private static func week(from sessions: [WorkoutSession], templates: [WorkoutTemplate], exercises: [Exercise]) -> WatchWeek {
        let catalog = Dictionary(exercises.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let calendar = WeekCalendar.calendar
        let start = WeekCalendar.startOfWeek(containing: .now)
        let end = calendar.date(byAdding: .day, value: 14, to: start)!
        var darkMode = EnvironmentValues()
        darkMode.colorScheme = .dark
        let workouts = sessions
            .filter { $0.scheduledFor >= start && $0.scheduledFor < end }
            .map { session in
                return WatchWorkout(
                    id: session.id,
                    name: session.workout.name,
                    color: session.workout.color.color.resolve(in: darkMode),
                    day: calendar.startOfDay(for: session.scheduledFor),
                    isDone: session.status == .done,
                    summary: session.workout.summaryText,
                    exercises: watchExercises(of: session.workout, catalog: catalog),
                )
            }
        let list = templates.map { template in
            WatchWorkoutTemplate(
                id: template.id,
                name: template.name,
                color: template.color.color.resolve(in: darkMode),
                summary: template.summaryText,
                exercises: watchExercises(of: template, catalog: catalog),
            )
        }
        return WatchWeek(workouts: workouts, templates: list)
    }

    /// A workout's exercises in order, each with its sets, written out for
    /// the Watch.
    ///
    /// > Important: Every exercise is included, even one missing from the
    /// > catalog (it reads "Exercise"). The Watch reports a finished workout
    /// > by position, so dropping one here would shift every one after it.
    static func watchExercises(of workout: WorkoutTemplate, catalog: [UUID: Exercise]) -> [WatchExercise] {
        workout.exercises.sorted { $0.order < $1.order }.map { entry in
            let exercise = catalog[entry.exerciseID]
            return WatchExercise(
                id: entry.id,
                name: entry.amrap == nil ? (exercise?.name ?? "Exercise") : "AMRAP",
                detail: detail(of: entry, exercise: exercise),
                sets: entry.sets.sorted { $0.order < $1.order }.map { set in
                    WatchSet(id: set.id, title: title(of: set, exercise: exercise))
                },
            )
        }
    }

    /// One set in a few characters, no unit: "10 × 20", a bodyweight move
    /// "8 × BW" (or "8 × BW + 10"), a hold "60 s", no weight entered "10".
    private static func title(of set: SetEntry, exercise: Exercise?) -> String {
        if exercise?.kind == .hold {
            return "\(Int((set.duration ?? 0).rounded())) s"
        }
        let weight = set.weight.flatMap { $0 > 0 ? LoadDisplayFormatter.trimmed($0) : nil }
        if exercise?.kind == .bodyweight {
            return weight.map { "\(set.reps) × BW + \($0)" } ?? "\(set.reps) × BW"
        }
        return weight.map { "\(set.reps) × \($0)" } ?? "\(set.reps)"
    }

    /// What's planned for one exercise of a workout, in the words the phone
    /// uses for a past session: "3 × 10 · 20 kg", "2 × 8 · BW", a hold
    /// "3 × 60 s". Cardio reads as its workout does: "30 min · 6 km".
    private static func detail(of entry: WorkoutExercise, exercise: Exercise?) -> String {
        if let amrap = entry.amrap {
            let moves = amrap.moves.count == 1 ? "1 move" : "\(amrap.moves.count) moves"
            return "\(amrap.minutes) min · \(moves)"
        }
        if let cardio = entry.cardio {
            var parts = ["\(Int((cardio.duration / 60).rounded())) min"]
            if let meters = cardio.distanceMeters, meters > 0 {
                parts.append("\((meters / 1000).formatted(.number.precision(.fractionLength(0...1)))) km")
            }
            return parts.joined(separator: " · ")
        }
        guard let exercise else {
            return entry.sets.count == 1 ? "1 set" : "\(entry.sets.count) sets"
        }
        // The planned sets, read as if they were a logged session, so the
        // wording can't drift from the phone's "Previous" line.
        return ExerciseSessionLog(sessionID: entry.id, date: .now, sets: entry.sets, effort: nil)
            .previousSummary(for: exercise)
    }
}

extension WatchSyncManager: WCSessionDelegate {
    /// Activation finished: send what's there now, since changes made before
    /// it were skipped.
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: (any Error)?) {
        Task { @MainActor in
            self.send()
        }
    }

    /// The Watch app was installed (or the Watch paired) after the last
    /// send, which was skipped for lack of it: send now.
    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { @MainActor in
            self.send()
        }
    }

    /// The Watch app came to the front while this app is running: make sure
    /// it has the latest week.
    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        guard session.isReachable else { return }
        Task { @MainActor in
            self.send()
        }
    }

    /// The Watch asked to plan a workout or to remove a planned one, or
    /// handed over a workout done on it.
    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        if let data = userInfo[WatchPlanRequest.userInfoKey] as? Data,
           let request = try? JSONDecoder().decode(WatchPlanRequest.self, from: data) {
            Task { @MainActor in
                self.plan(request)
            }
        }
        if let data = userInfo[WatchRemoveRequest.userInfoKey] as? Data,
           let request = try? JSONDecoder().decode(WatchRemoveRequest.self, from: data) {
            Task { @MainActor in
                self.remove(request)
            }
        }
        if let data = userInfo[WatchSessionResult.userInfoKey] as? Data,
           let result = try? JSONDecoder().decode(WatchSessionResult.self, from: data) {
            Task { @MainActor in
                self.finish(result)
            }
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    /// The user switched to another Watch: reconnect to the new one.
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
}
