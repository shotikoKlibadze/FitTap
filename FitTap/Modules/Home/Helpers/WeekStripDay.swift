import DesignSystem
import SwiftUI

/// What the week strip knows about one day: its date, the workout title and
/// color if any, the status that picks the cell's border and dot, and
/// whether it is today (the strip rings today white).
struct WeekStripDay: Identifiable, Hashable {
    let date: Date
    let title: String?
    let dotColor: Color?
    let status: WeekStripDayCell.Status
    let isToday: Bool

    init(
        date: Date,
        title: String? = nil,
        dotColor: Color? = nil,
        status: WeekStripDayCell.Status,
        isToday: Bool = false,
    ) {
        self.date = date
        self.title = title
        self.dotColor = dotColor
        self.status = status
        self.isToday = isToday
    }

    var id: Date { date }

    var number: Int { Calendar.current.component(.day, from: date) }
}
