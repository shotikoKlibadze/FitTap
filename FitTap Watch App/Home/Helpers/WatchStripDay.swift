import SwiftUI

/// One day of the strip, ready to draw: built by the screen model from the
/// week the phone sent.
struct WatchStripDay: Identifiable, Hashable {
    /// Midnight of the day.
    let id: Date
    /// "M", "T", "W"…
    let letter: String
    let number: Int
    let dotColor: Color?
    let status: WatchDayStatus
    let isToday: Bool
    var isSelected: Bool
}

#if DEBUG
extension WatchStripDay {
    /// This week: Monday done, today (Tuesday) empty and selected, workouts
    /// planned Wednesday, Friday and Sunday.
    static var samples: [WatchStripDay] {
        let calendar = WeekCalendar.calendar
        let days = WeekCalendar.days(ofWeekStarting: WeekCalendar.startOfWeek(containing: .now))
        let letters = ["M", "T", "W", "T", "F", "S", "S"]
        let workouts: [(WatchDayStatus, Color?)] = [
            (.done, .blue), (.free, nil), (.planned, .pink), (.free, nil), (.planned, .green), (.free, nil), (.planned, .yellow),
        ]
        return days.indices.map { index in
            WatchStripDay(
                id: days[index],
                letter: letters[index],
                number: calendar.component(.day, from: days[index]),
                dotColor: workouts[index].1,
                status: workouts[index].0,
                isToday: index == 1,
                isSelected: index == 1,
            )
        }
    }
}
#endif
