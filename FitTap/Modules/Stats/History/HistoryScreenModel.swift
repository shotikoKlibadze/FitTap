import FactoryKit
import Foundation

/// Every month with history, from the first month anything was done or
/// missed up to this one, each worked out into totals and weeks
/// (`HistoryMonth`). Opens on the month the user tapped on Stats. A done
/// workout opens its details; a missed one, its plan.
@MainActor
@Observable
final class HistoryScreenModel {
    var destination: HistoryScreenDestination?
    /// The month on screen, by its first day.
    var selectedMonth: Date
    private(set) var months: [HistoryMonth] = []

    @ObservationIgnored @Injected(\.workoutSessionStore) private var sessionStore
    @ObservationIgnored @Injected(\.statsStore) private var statsStore

    init(month: Date) {
        selectedMonth = Self.start(of: month)
    }

    /// Changes whenever a session is saved; the screen reloads on it.
    var dataRevision: Int { statsStore.revision }

    /// The toolbar's title: the month on screen.
    var title: String {
        months.first { $0.id == selectedMonth }?.title ?? ""
    }

    func reload() {
        let sessions = sessionStore.sessions
        let calendar = WeekCalendar.calendar
        let thisMonth = Self.start(of: .now)
        let oldest = sessions.filter { $0.status != .planned }.map { Self.start(of: $0.scheduledFor) }.min() ?? thisMonth
        // The tapped month always has a page, even one with nothing in it.
        let first = min(oldest, selectedMonth)
        let last = max(thisMonth, selectedMonth)
        let newBests = statsStore.sessionsWithNewBest()
        var monthStarts: [Date] = []
        var month = first
        while month <= last {
            monthStarts.append(month)
            guard let next = calendar.date(byAdding: .month, value: 1, to: month) else { break }
            month = next
        }
        months = monthStarts.map { HistoryMonth(month: $0, sessions: sessions, newBests: newBests) }
    }

    /// A done workout opens its details: time, heart rate, calories,
    /// effort. A missed one opens its plan, as on Home.
    func didTapWorkout(id: UUID) {
        guard let session = sessionStore.session(id: id) else { return }
        switch session.status {
        case .done:
            destination = .workoutDetails(sessionID: session.id)
        case .planned, .missed:
            destination = .workout(session.workout.id, .plannedSession(session.id))
        }
    }

    private static func start(of date: Date) -> Date {
        WeekCalendar.calendar.dateInterval(of: .month, for: date)?.start ?? date
    }
}
