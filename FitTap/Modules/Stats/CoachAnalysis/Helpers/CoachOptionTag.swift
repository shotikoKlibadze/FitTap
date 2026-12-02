import Foundation

/// A small label under an option: "Recommended", "Best for strength",
/// "Aggressive".
struct CoachOptionTag: Identifiable, Hashable {
    enum Style: Hashable {
        /// The coach's pick: green.
        case recommended
        /// What the option is good for: gold.
        case strength
        /// What the option is good for: green, quieter.
        case muscle
        /// A warning: red.
        case risky
    }

    let title: String
    let style: Style

    var id: String { title }
}
