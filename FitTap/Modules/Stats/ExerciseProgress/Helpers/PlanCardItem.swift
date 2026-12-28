import Foundation

/// Everything the reps and weight card shows: what the exercise is done as
/// now ("8 × 20 kg /side"), the numbers picked on it ("10 reps",
/// "20 kg /side"), and its Adopt button and the line under it.
struct PlanCardItem: Hashable {
    let current: String
    let reps: String
    let weight: String
    let adoptTitle: String
    let canAdopt: Bool
    let isAdopting: Bool
    let caption: String
}

#if DEBUG
extension PlanCardItem {
    static func sample(reps: Int = 8, weight: Double = 20, isAdopting: Bool = false) -> PlanCardItem {
        let changed = reps != 8 || weight != 20
        let load = "\(weight.formatted()) kg /side"
        return PlanCardItem(
            current: "8 × 20 kg /side",
            reps: "\(reps) reps",
            weight: load,
            adoptTitle: changed ? "Adopt \(reps) × \(load)" : "Pick new reps or weight",
            canAdopt: changed,
            isAdopting: isAdopting,
            caption: changed
                ? "Changes Bench Press in every workout that has it. Logged workouts stay as they were."
                : "That's what you do now.",
        )
    }
}
#endif
