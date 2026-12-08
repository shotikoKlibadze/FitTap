import Foundation

/// Why `CoachAI` could not give a brief, beyond whatever the model itself
/// reported.
enum CoachAIError: Error {
    /// No cloud model can be used in this build (see `CoachCloudModel`).
    case noCloudModel
    /// The model answered, but with no analysis and no choices.
    case emptyAnswer
}
