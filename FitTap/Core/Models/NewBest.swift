import Foundation

/// One exercise beating its best set ever, in one session: the set that did
/// it and the best it beat. "Better" means heavier, or as heavy for more
/// reps, or held longer (`LoggedSet.rank`). An exercise's first session sets
/// no record, and failed sets never count. Worked out by
/// `StatsStore.newBests()`.
struct NewBest: Hashable, Sendable {
    /// What made it better, in the order sets are compared.
    enum Kind: Hashable, Sendable {
        case heavier
        case moreReps
        case longerHold
    }

    let exerciseID: UUID
    let sessionID: UUID
    /// The best set of this session.
    let set: LoggedSet
    /// The best before it, from an earlier session.
    let previous: LoggedSet

    var kind: Kind {
        if (set.weight ?? 0) > (previous.weight ?? 0) { return .heavier }
        if set.reps > previous.reps { return .moreReps }
        return .longerHold
    }
}
