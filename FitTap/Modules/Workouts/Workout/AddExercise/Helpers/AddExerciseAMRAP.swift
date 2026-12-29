import Foundation

/// Whether Add Exercise offers its AMRAP mode, in which the picks become
/// the moves of one AMRAP block instead of separate exercises.
enum AddExerciseAMRAP: Hashable, Sendable {
    /// No AMRAP pill: a cardio workout, or a workout being done.
    case hidden
    /// The pill is there and starts off.
    case offered
    /// Opened from an AMRAP card's "Add move": the mode is on and stays on,
    /// and the picks join that block.
    case addingMoves(blockID: UUID)
}
