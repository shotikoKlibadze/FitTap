import Foundation

/// One finished cardio session, ready to show: the exercise ("Running"),
/// the day and a run's distance ("Sun, Dec 7 · 6.2 km"), and how long it
/// took ("35 min").
struct CardioSessionItem: Identifiable, Hashable {
    let id: UUID
    let sessionID: UUID
    let name: String
    let detail: String
    let total: String
}

#if DEBUG
extension CardioSessionItem {
    static let samples: [CardioSessionItem] = [
        CardioSessionItem(id: UUID(), sessionID: UUID(), name: "Running", detail: "Sun, Dec 7 · 6.2 km", total: "35 min"),
        CardioSessionItem(id: UUID(), sessionID: UUID(), name: "Sparring", detail: "Thu, Dec 4", total: "1 h 30 min"),
        CardioSessionItem(id: UUID(), sessionID: UUID(), name: "Running", detail: "Sat, Nov 29 · 5 km", total: "29 min"),
    ]
}
#endif
