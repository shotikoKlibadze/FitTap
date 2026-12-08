import Foundation

/// One of the three ways forward on a coach's brief, as the model wrote
/// it: a short name, exactly what to do, why, and what it's good for.
struct BriefChoice: Hashable, Sendable {
    /// Which of the three places it fills.
    let slot: BriefSlot
    /// "Repeat the weight".
    let title: String
    /// "21.25 kg × 4 sets of 8".
    let target: String
    /// The weight for every set, in kg as entered for the exercise; nil
    /// when the choice uses none. With `reps`, what Adopt would plan.
    let weight: Double?
    /// The reps per set; nil when the choice is measured in time.
    let reps: Int?
    /// One sentence on why.
    let reason: String
    let tags: [BriefTag]
}
