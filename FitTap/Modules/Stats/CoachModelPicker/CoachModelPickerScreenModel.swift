#if DEBUG
import Foundation

/// A debug-only stop between an exercise's suggestion card and its
/// coach's brief: pick which cloud model writes the brief.
///
/// It is there for comparing models. Open the brief with one, go back,
/// open it with another, and read the two answers to the same history.
/// Release builds never show it; the card opens the brief directly.
@MainActor
@Observable
final class CoachModelPickerScreenModel {
    let exerciseID: UUID
    let models = CoachCloudModelChoice.allCases
    var destination: CoachModelPickerScreenDestination?

    init(exerciseID: UUID) {
        self.exerciseID = exerciseID
    }

    func didPick(_ model: CoachCloudModelChoice) {
        destination = .coachAnalysis(exerciseID: exerciseID, model: model)
    }
}
#endif
