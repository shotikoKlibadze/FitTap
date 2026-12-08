import Foundation

/// One of the three ways forward on a coach's brief, as the model wrote
/// it: a short name, exactly what to do, why, and what it's good for.
struct BriefChoice: Hashable, Sendable {
    /// "Repeat the weight".
    let title: String
    /// "21.25 kg × 4 sets of 8".
    let target: String
    /// One sentence on why.
    let reason: String
    let tags: [BriefTag]
}
