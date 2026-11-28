import Foundation

/// One week of a History month: its dates ("Oct 27 – Nov 2"), how many
/// workouts were done in it, and its workouts, newest first. Only the days
/// inside the month are listed, even when the week runs past its edge.
struct HistoryWeek: Identifiable, Hashable {
    /// The week's Monday.
    let id: Date
    let title: String
    /// "4 workouts"; missed ones don't count.
    let count: String
    let workouts: [HistoryWorkoutItem]
}

#if DEBUG
extension HistoryWeek {
    static let samples: [HistoryWeek] = [
        HistoryWeek(id: .now, title: "Oct 27 – Nov 2", count: "3 workouts", workouts: Array(HistoryWorkoutItem.samples.prefix(3))),
        HistoryWeek(id: .distantPast, title: "Oct 20 – 26", count: "0 workouts", workouts: [HistoryWorkoutItem.samples[3]]),
    ]
}
#endif
