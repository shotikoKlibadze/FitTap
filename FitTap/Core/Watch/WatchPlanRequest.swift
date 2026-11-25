import Foundation

/// The Watch asking the phone to put a workout on a day. The phone owns the
/// data, so the Watch only asks; the new session then comes back in the next
/// `WatchWeek`. Shared by both targets. It travels as JSON in a
/// WatchConnectivity user-info transfer under `userInfoKey`, which is queued
/// until the phone app next runs.
nonisolated struct WatchPlanRequest: Codable, Sendable, Hashable {
    /// The id the new session gets, chosen by the Watch so the workout it
    /// already shows and the phone's session are the same one. Sending the
    /// request twice adds it once.
    let sessionID: UUID
    /// Which of the user's workouts.
    let templateID: UUID
    /// The day to plan it for.
    let day: Date

    static let userInfoKey = "plan"
}
