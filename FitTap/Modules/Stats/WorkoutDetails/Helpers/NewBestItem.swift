import Foundation

/// One new best on a finished workout, ready for `NewBestCard`: the
/// exercise, the best it beat and the new one, and the coach's note about
/// it, which fills in while the language model writes it.
struct NewBestItem: Identifiable, Hashable {
    /// The exercise.
    let id: UUID
    let exerciseName: String
    /// "20 kg × 10".
    let previous: String
    /// "22.5 kg × 6".
    let now: String
    /// Empty until the coach starts writing.
    var note: String
}

#if DEBUG
extension NewBestItem {
    static let samples: [NewBestItem] = [
        NewBestItem(id: UUID(), exerciseName: "Bench Press", previous: "20 kg × 10", now: "22.5 kg × 6", note: "Your heaviest bench yet, up from 20 kg, a best that had stood for 3 weeks."),
        NewBestItem(id: UUID(), exerciseName: "Triceps Pushdown", previous: "25 kg × 10", now: "25 kg × 12", note: ""),
    ]
}
#endif
