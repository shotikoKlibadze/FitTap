import Foundation

/// A workout done on the Watch, handed to the phone to save. The phone owns
/// the data, so the Watch only reports; the next `WatchWeek` then shows the
/// session done. Shared by both targets. It travels as JSON in a
/// WatchConnectivity user-info transfer under `userInfoKey`, queued until
/// the phone app next runs.
///
/// > Important: Exercises and sets are reported by position, not by id.
/// > Starting a session on the phone gives its exercises and sets fresh ids
/// > (it takes its own copy of the workout), so the ids the Watch was sent
/// > no longer exist by the time the result is saved. The order never
/// > changes, so `exercises[1].sets[0]` is the second exercise's first set.
nonisolated struct WatchSessionResult: Codable, Sendable, Hashable {
    /// What happened to one set.
    nonisolated enum SetState: String, Codable, Sendable {
        /// Never checked.
        case open
        case done
        /// Attempted, not completed.
        case failed
    }

    /// One exercise's sets in order, and how it felt.
    nonisolated struct Exercise: Codable, Sendable, Hashable {
        let sets: [SetState]
        /// The phone's `Effort` by its raw value: "easy", "medium", "hard".
        let effort: String?
    }

    /// The planned session that was worked through.
    let sessionID: UUID
    let startedAt: Date
    let endedAt: Date
    /// Every exercise of the workout, in the order the phone sent them.
    let exercises: [Exercise]
    /// The workout the Watch saved to Health, when it recorded one.
    var healthKitWorkoutID: UUID? = nil

    static let userInfoKey = "session"
}
