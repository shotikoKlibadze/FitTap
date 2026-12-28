import Foundation

/// One finished cardio session, ready for its card. A run leads with its
/// distance ("7.50" "km") and gives its time ("59:15") on the right; a
/// session with no distance (sparring) leads with its time ("45" "min")
/// and has nothing on the right. Under the headline, the exercise and the
/// day ("Running · Sat, Oct 31").
struct CardioSessionItem: Identifiable, Hashable {
    let id: UUID
    let sessionID: UUID
    let headline: String
    let headlineUnit: String
    let subtitle: String
    /// The time on the right; nil when the headline already is the time.
    let time: String?
    /// A distance exercise (a run): its card's rail is green, any other's
    /// blue.
    let isRun: Bool
}

#if DEBUG
extension CardioSessionItem {
    static let samples: [CardioSessionItem] = [
        CardioSessionItem(id: UUID(), sessionID: UUID(), headline: "7.50", headlineUnit: "km", subtitle: "Running · Sat, Oct 31", time: "59:15", isRun: true),
        CardioSessionItem(id: UUID(), sessionID: UUID(), headline: "90", headlineUnit: "min", subtitle: "Sparring · Tue, Oct 27", time: nil, isRun: false),
        CardioSessionItem(id: UUID(), sessionID: UUID(), headline: "5.02", headlineUnit: "km", subtitle: "Running · Sat, Oct 24", time: "41:50", isRun: true),
    ]
}
#endif
