import Foundation

/// One month of cardio sessions on the Cardio screen: its name ("October",
/// or "October 2025" outside this year), a summary ("8 sessions · 43.3 km",
/// without the distance when nothing was run), and its sessions, newest
/// first.
struct CardioMonthSection: Identifiable, Hashable {
    /// The month's first day.
    let id: Date
    let title: String
    let summary: String
    let items: [CardioSessionItem]
}

#if DEBUG
extension CardioMonthSection {
    static let samples: [CardioMonthSection] = [
        CardioMonthSection(id: .now, title: "October", summary: "3 sessions · 12.5 km", items: CardioSessionItem.samples),
        CardioMonthSection(id: .distantPast, title: "September", summary: "1 session · 4.2 km", items: [
            CardioSessionItem(id: UUID(), sessionID: UUID(), headline: "4.20", headlineUnit: "km", subtitle: "Running · Tue, Sep 6", time: "36:20", isRun: true),
        ]),
    ]
}
#endif
