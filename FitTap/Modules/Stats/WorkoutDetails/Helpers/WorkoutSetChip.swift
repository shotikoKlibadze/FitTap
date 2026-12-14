import Foundation

/// One set of a finished workout as text on the exercise's line:
/// reps × weight ("10×20"), a hold's time, or a cardio effort's time and
/// distance.
struct WorkoutSetChip: Identifiable, Hashable {
    enum Style: Hashable {
        /// Checked off as planned.
        case done
        /// Checked off as failed: red.
        case failed
        /// Never checked off: faded.
        case notDone
    }

    let id: UUID
    let text: String
    let style: Style
}
