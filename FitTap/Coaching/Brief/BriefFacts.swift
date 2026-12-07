import Foundation

/// Everything the cloud model is told when it analyses one exercise: its
/// name, how its weights are meant, and every session logged for it.
///
/// These are the only facts the analysis may use.
struct BriefFacts: Sendable {
    let exerciseName: String
    /// How the weights are meant, in words ("per side", "per hand",
    /// "added on top of bodyweight"); nil when a weight is simply the
    /// whole load.
    let loadNote: String?
    /// Every logged session of the exercise, newest first.
    let history: [ExerciseSessionLog]
}
