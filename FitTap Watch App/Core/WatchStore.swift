import Foundation
import Observation
import WatchConnectivity

/// Everything the Watch app shows: the week and the workout list as the
/// iPhone last sent them, plus what was just added, removed or finished on
/// the Watch.
/// One instance, made by the app and handed to every screen. The phone owns
/// the data: it sends the latest copy as the
/// WatchConnectivity application context, and the system hands it over at
/// activation (even if it arrived while the app wasn't running) and whenever
/// a newer one comes in. A workout added, removed or finished here shows at
/// once and is sent to the phone; the change counts as the phone's once the
/// phone's week agrees.
@MainActor
@Observable
final class WatchStore: NSObject {
    /// The phone's last copy.
    private var received = WatchWeek.empty
    /// Workouts added on the Watch that the phone's copy doesn't have yet.
    /// Kept in memory only: the request itself is queued by the system.
    private var pending: [WatchWorkout] = []
    /// Workouts removed on the Watch. Kept for as long as the app runs: an
    /// id is never reused, so hiding one for good costs nothing, and the
    /// phone's copy may still have it until the request arrives.
    private var removed: Set<UUID> = []
    /// Workouts finished on the Watch. Kept for as long as the app runs, so
    /// one stays done even while the phone's copy still says planned.
    private var finished: Set<UUID> = []

    /// What the Watch shows: the phone's week with the pending workouts on
    /// it, the removed ones taken off and the finished ones marked done.
    var week: WatchWeek {
        var week = received
        week.workouts += pending
        week.workouts.removeAll { removed.contains($0.id) }
        week.workouts = week.workouts.map { workout in
            guard finished.contains(workout.id), !workout.isDone else { return workout }
            return WatchWorkout(
                id: workout.id,
                name: workout.name,
                color: workout.color,
                day: workout.day,
                isDone: true,
                summary: workout.summary,
                exercises: workout.exercises,
            )
        }
        return week
    }

    override init() {
        super.init()
        #if DEBUG && targetEnvironment(simulator)
        // No phone sends a week to the simulator: show a made-up one.
        received = .sample
        #endif
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// Puts one of the user's workouts on `day`: it shows straight away, and
    /// the phone is asked to plan it.
    func plan(_ template: WatchWorkoutTemplate, on day: Date) {
        let request = WatchPlanRequest(sessionID: UUID(), templateID: template.id, day: day)
        pending.append(WatchWorkout(
            id: request.sessionID,
            name: template.name,
            color: template.color,
            day: day,
            isDone: false,
            summary: template.summary,
            exercises: template.exercises,
        ))
        send(request, under: WatchPlanRequest.userInfoKey)
    }

    /// Takes a planned workout off its day: it goes straight away, and the
    /// phone is asked to remove it. One added here a moment ago goes the
    /// same way: its plan request is already queued, and this one follows it.
    func remove(_ workoutID: UUID) {
        pending.removeAll { $0.id == workoutID }
        removed.insert(workoutID)
        send(WatchRemoveRequest(sessionID: workoutID), under: WatchRemoveRequest.userInfoKey)
    }

    /// Shows a workout done straight away, while its recording is still
    /// being saved and before `finish(_:)` hands it to the phone.
    func markFinished(_ workoutID: UUID) {
        finished.insert(workoutID)
    }

    /// Records a workout done on the Watch: it shows done straight away, and
    /// the phone is handed what was logged, to save.
    func finish(_ result: WatchSessionResult) {
        finished.insert(result.sessionID)
        send(result, under: WatchSessionResult.userInfoKey)
    }

    /// Queues something for the phone. The system keeps the queue and
    /// delivers it in order when the phone app next runs.
    private func send(_ value: some Encodable, under key: String) {
        guard
            WCSession.isSupported(),
            WCSession.default.activationState == .activated,
            let data = try? JSONEncoder().encode(value)
        else { return }
        WCSession.default.transferUserInfo([key: data])
    }

    /// The week inside an application context, if it holds one.
    nonisolated private static func week(in context: [String: Any]) -> WatchWeek? {
        guard let data = context[WatchWeek.contextKey] as? Data else { return nil }
        return try? JSONDecoder().decode(WatchWeek.self, from: data)
    }

    private func apply(_ week: WatchWeek?) {
        guard let week else { return }
        received = week
        // The phone has them now.
        let known = Set(week.workouts.map(\.id))
        pending.removeAll { known.contains($0.id) }
        // The phone refused a removal when it reports the workout done:
        // show it again.
        removed.subtract(week.workouts.filter(\.isDone).map(\.id))
    }
}

extension WatchStore: WCSessionDelegate {
    /// Picks up the last week the phone sent, which may have arrived while
    /// the app was closed.
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: (any Error)?) {
        let week = Self.week(in: session.receivedApplicationContext)
        Task { @MainActor in self.apply(week) }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        let week = Self.week(in: applicationContext)
        Task { @MainActor in self.apply(week) }
    }
}
