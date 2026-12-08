import FoundationModels

/// What a choice on the coach's brief is good for, or how risky it is.
///
/// The model picks from this list and nothing else, so a tag can never be
/// misspelled or made up. "Recommended" is not in it on purpose: the model
/// puts its pick first, and the screen labels the first choice itself.
@Generable
enum BriefTag: Hashable, Sendable {
    case bestForStrength
    case bestForMuscle
    /// The fastest step, and the most likely to end in missed sets.
    case aggressive
    /// The step least likely to go wrong.
    case safest
}
