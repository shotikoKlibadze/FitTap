import Foundation

/// How the picks on Add Exercise go into the workout. Chosen from the
/// picker pinned ahead of the filter chips.
enum AddExerciseMode: Hashable, CaseIterable, Sendable {
    /// Each pick becomes its own exercise.
    case normal
    /// The picks become the moves of one AMRAP block, in tap order.
    case amrap
    /// The picks are done back to back as one superset. Listed, but not
    /// built yet, so it can't be chosen.
    case superset

    /// The name on the picker's chip and in its list.
    var title: String {
        switch self {
        case .normal: "Default"
        case .amrap: "AMRAP"
        case .superset: "Superset · soon"
        }
    }

    /// The picks go in as one block instead of one by one. The picker's
    /// chip turns green for these, so the mode being on is hard to miss.
    var groupsPicks: Bool {
        self != .normal
    }

    /// Whether choosing it does anything yet.
    var isAvailable: Bool {
        self != .superset
    }
}
