import Foundation

/// One way forward for an exercise: the weight and reps every set of it
/// is planned at once the user adopts it.
struct ProgressionOption: Identifiable, Hashable, Sendable {
    let kind: ProgressionOptionKind
    /// As entered for the exercise (per side, per hand…), in kg.
    let weight: Double
    let reps: Int

    var id: ProgressionOptionKind { kind }
}
