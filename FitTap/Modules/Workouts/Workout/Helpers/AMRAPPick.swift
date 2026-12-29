import Foundation

/// The moves picked in Add Exercise's AMRAP mode, handed back to the
/// workout through `WorkoutCheckpoints.addAMRAP`.
struct AMRAPPick: Hashable, Sendable {
    /// The exercises, in the order they were tapped — the order of a round.
    let exerciseIDs: [UUID]
    /// The block the moves join; nil makes a new block.
    let blockID: UUID?
}
