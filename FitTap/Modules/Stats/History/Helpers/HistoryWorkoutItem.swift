import SwiftUI

/// One workout in History, ready to draw: its colour bar, name, a "New
/// best" mark, the line under the name, and how long it took.
struct HistoryWorkoutItem: Identifiable, Hashable {
    /// The session.
    let id: UUID
    let name: String
    let color: Color
    /// "Fri 31 · 6 exercises · 21 sets", "Thu 30 · 5.2 km · 5:23 /km", or
    /// for a missed one just "Fri 24" (the view adds "Missed").
    let detail: String
    /// "52 min"; nil for a missed workout.
    let duration: String?
    let isMissed: Bool
    /// Some exercise beat its best set ever in this session.
    let isNewBest: Bool
}

#if DEBUG
extension HistoryWorkoutItem {
    static let samples: [HistoryWorkoutItem] = [
        HistoryWorkoutItem(id: UUID(), name: "Push Day", color: .pink, detail: "Fri 31 · 6 exercises · 21 sets", duration: "52 min", isMissed: false, isNewBest: false),
        HistoryWorkoutItem(id: UUID(), name: "Easy Run", color: .green, detail: "Thu 30 · 5.2 km · 5:23 /km", duration: "28 min", isMissed: false, isNewBest: false),
        HistoryWorkoutItem(id: UUID(), name: "Pull Day", color: .purple, detail: "Wed 29 · 6 exercises · 21 sets", duration: "58 min", isMissed: false, isNewBest: true),
        HistoryWorkoutItem(id: UUID(), name: "Push Day", color: .pink, detail: "Fri 24", duration: nil, isMissed: true, isNewBest: false),
    ]
}
#endif
