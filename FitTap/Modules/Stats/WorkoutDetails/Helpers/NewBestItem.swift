import Foundation

/// One new best on a finished workout, ready for `NewBestList`: the
/// exercise, the new best set, and what got better ("Weight up 2.5 kg",
/// "Reps up 2").
struct NewBestItem: Identifiable, Hashable {
    /// The exercise.
    let id: UUID
    let exerciseName: String
    /// "22.5 kg × 6".
    let now: String
    /// "Weight up 2.5 kg", "Reps up 2" or "Hold up 15 s".
    let improvement: String
}

#if DEBUG
extension NewBestItem {
    static let samples: [NewBestItem] = [
        NewBestItem(id: UUID(), exerciseName: "Bench Press", now: "22.5 kg × 6", improvement: "Weight up 2.5 kg"),
        NewBestItem(id: UUID(), exerciseName: "Triceps Pushdown", now: "25 kg × 12", improvement: "Reps up 2"),
    ]
}
#endif
