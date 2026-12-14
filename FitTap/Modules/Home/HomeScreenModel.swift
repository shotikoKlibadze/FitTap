import DesignSystem
import FactoryKit
import Foundation
import SwiftUI

@MainActor
@Observable
final class HomeScreenModel {
    var destination: HomeScreenDestination?
    /// The day the plan sheet is open for; non-nil shows it.
    var planningDay: Date?
    /// The week the strip is showing — its Monday. Drives the week list.
    var currentWeek: Date?
    /// The day whose card shows under the strip; today to begin with. Only a
    /// tap changes it — paging to another week leaves it where it was.
    var selectedDay: Date?

    @ObservationIgnored
    @Injected(\.workoutSessionStore) private var sessionStore

    private let thisWeekStart: Date
    init() {
        let thisWeekStart = WeekCalendar.startOfWeek(containing: .now)
        self.thisWeekStart = thisWeekStart
        currentWeek = thisWeekStart
        selectedDay = WeekCalendar.calendar.startOfDay(for: .now)
    }

    private var calendar: Calendar { WeekCalendar.calendar }
    private var today: Date { calendar.startOfDay(for: .now) }

    // MARK: - Week strip

    /// From the week holding the 1st of the month before the oldest logged
    /// workout's (or this month's, with nothing logged) to the week holding
    /// the last day of next month, oldest first — history plus a month either
    /// side, never endless blanks.
    private var weekStarts: [Date] {
        let oldestLog = sessionStore.sessions
            .filter { $0.status == .done }
            .map(\.scheduledFor)
            .min() ?? today
        let oldestMonth = calendar.dateInterval(of: .month, for: min(oldestLog, today))!.start
        let firstWeek = WeekCalendar.startOfWeek(containing: calendar.date(byAdding: .month, value: -1, to: oldestMonth)!)
        let nextMonth = calendar.dateInterval(of: .month, for: calendar.date(byAdding: .month, value: 1, to: today)!)!
        let lastWeek = WeekCalendar.startOfWeek(containing: calendar.date(byAdding: .day, value: -1, to: nextMonth.end)!)
        let calendar = calendar
        return Array(sequence(first: firstWeek) { calendar.date(byAdding: .day, value: 7, to: $0)! }
            .prefix { $0 <= lastWeek })
    }

    var weeks: [WeekStripWeek] {
        weekStarts.map { start in
            WeekStripWeek(start: start, days: WeekCalendar.days(ofWeekStarting: start).map { stripDay($0) })
        }
    }

    private func stripDay(_ date: Date) -> WeekStripDay {
        if let session = session(on: date) {
            return WeekStripDay(
                date: date,
                title: session.workout.name,
                dotColor: session.workout.color.color,
                status: cellStatus(for: session.status),
                isToday: date == today,
            )
        }
        return WeekStripDay(
            date: date,
            title: date == today ? "Today" : nil,
            status: date < today ? .passed : .free,
            isToday: date == today,
        )
    }

    private func cellStatus(for status: WorkoutSessionStatus) -> WeekStripDayCell.Status {
        switch status {
        case .done: .done
        case .planned: .planned
        case .missed: .missed
        }
    }

    /// "Last Week" / "This Week" / "Next Week", or the dates for any other.
    /// Home's large navigation title: it changes as the week strip is swiped.
    var weekTitle: String {
        guard let currentWeek else { return "" }
        let offset = calendar.dateComponents([.weekOfYear], from: thisWeekStart, to: currentWeek).weekOfYear
        switch offset {
        case -1: return "Last Week"
        case 0: return "This Week"
        case 1: return "Next Week"
        default: return rangeText(forWeekStarting: currentWeek)
        }
    }

    /// "Today" sits in the bar only while the strip is on another week.
    var showsToday: Bool { currentWeek != thisWeekStart }

    // MARK: - Selected day

    var dayTitle: String? {
        guard let selectedDay else { return nil }
        return selectedDay == today ? "Today" : dateText(selectedDay)
    }

    var dayItem: SessionCardItem? {
        guard let selectedDay else { return nil }
        return session(on: selectedDay).map { cardItem($0) }
    }

    /// What the add card offers on a day with nothing on it: a past day can
    /// only be logged, today and later can be planned. The section header
    /// above it names the day.
    var dayAddTitle: String? {
        guard let selectedDay, dayItem == nil else { return nil }
        return selectedDay < today ? "Log workout" : "Plan workout"
    }

    // MARK: - Week list

    var weekListTitle: String {
        guard let currentWeek else { return "" }
        return currentWeek == thisWeekStart ? "Ongoing Week" : rangeText(forWeekStarting: currentWeek)
    }

    var weekItems: [SessionCardItem] {
        guard let currentWeek else { return [] }
        let end = calendar.date(byAdding: .day, value: 7, to: currentWeek)!
        return sessionStore.sessions
            .filter { $0.scheduledFor >= currentWeek && $0.scheduledFor < end }
            .sorted { $0.scheduledFor < $1.scheduledFor }
            .map { cardItem($0) }
    }

    // MARK: - Intents

    /// "Today" in the bar: back to this week with today selected.
    func didTapToday() {
        currentWeek = thisWeekStart
        selectedDay = today
    }

    /// The empty day's add card opens the sheet: to plan today or later, to
    /// log a past day.
    func didTapPlanWorkout() {
        guard let selectedDay else { return }
        planningDay = selectedDay
    }

    /// A workout tapped in the sheet: the sheet closes and the workout opens,
    /// offering "Plan for …" that day — or, for a past day, "Log for …".
    func didOpenWorkoutWhilePlanning(id: UUID) {
        guard let day = planningDay else { return }
        planningDay = nil
        destination = .workout(id, day < today ? .logging(day) : .planning(day))
    }

    func didTapNewWorkoutWhilePlanning() {
        planningDay = nil
        destination = .newWorkout
    }

    /// A session card swiped away: the session is deleted, no confirmation.
    func didDeleteSession(id: UUID) {
        sessionStore.remove(id: id)
    }

    /// Opens the session. A finished one opens the same details History
    /// shows; a planned or missed one opens its workout, which can still
    /// move to another day.
    func didTapSession(id: UUID) {
        guard let session = sessionStore.sessions.first(where: { $0.id == id }) else { return }
        switch session.status {
        case .planned, .missed:
            destination = .workout(session.workout.id, .plannedSession(session.id))
        case .done:
            destination = .workoutDetails(sessionID: session.id)
        }
    }

    // MARK: - Helpers

    /// The card for a session, its length taken from the user's own history.
    private func cardItem(_ session: WorkoutSession) -> SessionCardItem {
        SessionCardItem(session: session, typicalMinutes: sessionStore.sessions.typicalMinutes(ofWorkout: session.workout.id))
    }

    private func session(on day: Date) -> WorkoutSession? {
        sessionStore.sessions(on: day).first
    }

    private func dateText(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    /// "Sep 14 – 20", or "Aug 31 – Sep 6" when the week crosses a month.
    private func rangeText(forWeekStarting start: Date) -> String {
        let end = calendar.date(byAdding: .day, value: 6, to: start)!
        let startText = start.formatted(.dateTime.month(.abbreviated).day())
        let endText = calendar.isDate(start, equalTo: end, toGranularity: .month)
            ? end.formatted(.dateTime.day())
            : end.formatted(.dateTime.month(.abbreviated).day())
        return "\(startText) – \(endText)"
    }
}
