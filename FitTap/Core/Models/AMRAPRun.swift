import Foundation

/// An AMRAP block being done: the rounds counted so far and where its
/// clock stands. It lives on the block from Start (or "Log without timer")
/// until the rounds are confirmed, and is saved with the session, so
/// leaving the screen or the app doesn't lose the count.
///
/// The clock is one of three things:
/// - running: `endsAt` is set — and once that moment passes, time is up;
/// - paused: `secondsLeft` is set;
/// - stopped: both nil — the rounds are being settled.
struct AMRAPRun: Hashable, Codable, Sendable {
    var rounds: Int
    /// When the countdown reaches zero, while it runs.
    var endsAt: Date?
    /// What was left on the clock when it was paused.
    var secondsLeft: TimeInterval?
    /// False when the rounds are logged without the app's timer.
    var isTimed: Bool

    init(rounds: Int = 0, endsAt: Date? = nil, secondsLeft: TimeInterval? = nil, isTimed: Bool) {
        self.rounds = rounds
        self.endsAt = endsAt
        self.secondsLeft = secondsLeft
        self.isTimed = isTimed
    }
}
