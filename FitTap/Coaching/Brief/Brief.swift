import Foundation

/// A coach's brief on one exercise, as far as the cloud model has written
/// it: the short analysis, then up to three choices for what to do next,
/// one per `BriefSlot`, in slot order.
///
/// While the brief is streaming, a value of this may be half-finished: the
/// analysis may stop mid-sentence and the last choice may be missing its
/// reason. Each new value replaces the one before.
struct Brief: Hashable, Sendable {
    let analysis: String
    let choices: [BriefChoice]
}
