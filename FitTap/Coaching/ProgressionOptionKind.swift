import Foundation

/// The three ways forward the coach's brief offers when it's time to
/// progress an exercise, in the order they're shown.
enum ProgressionOptionKind: CaseIterable, Hashable, Sendable {
    /// One weight step up, with fewer reps for now: the reps build back up
    /// over the next sessions.
    case loadJump
    /// One weight step up at the same reps. The quickest step, and the most
    /// likely to end in missed sets.
    case holdReps
    /// Same weight, one more rep per set.
    case repClimb
}
