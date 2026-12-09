import Foundation

/// One value the user sets by hand on the Custom card, shown as a button
/// with the value on it ("8 reps", "21.25 kg /side"). Tapping it opens the
/// same picker sheet that workout creation uses for that value.
struct CoachOptionField: Identifiable, Hashable {
    enum Kind: Hashable {
        case reps
        case weight
    }

    let kind: Kind
    /// The current value, as it reads on the button.
    let title: String

    var id: Kind { kind }
}
