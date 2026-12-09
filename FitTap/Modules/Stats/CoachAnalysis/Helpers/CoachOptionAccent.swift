import Foundation

/// The colour an option card leads with: its letter's ring and its target.
/// The card turns each case into a colour.
enum CoachOptionAccent: Hashable {
    /// Gold: the strength-first step, and the default.
    case strength
    /// Red: the risky step.
    case risky
    /// Green: the gentle step.
    case muscle
    /// Purple: the user's own numbers.
    case custom
}
