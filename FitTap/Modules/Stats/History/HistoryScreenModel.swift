import FactoryKit
import Foundation

/// One month of history, worked out into totals and weeks
/// (`HistoryMonth`): the month the user tapped on Stats. A done workout
/// opens its details; a missed one, its plan.
@MainActor
@Observable
final class HistoryScreenModel {
    var destination: HistoryScreenDestination?
    /// Nil until the first reload.
    private(set) var month: HistoryMonth?

    /// The month's first day.
    private let monthStart: Date

    @ObservationIgnored @Injected(\.workoutSessionStore) private var sessionStore
    @ObservationIgnored @Injected(\.statsStore) private var statsStore

    /// - Parameter month: Any day in the month to show.
    init(month: Date) {
        monthStart = WeekCalendar.calendar.dateInterval(of: .month, for: month)?.start ?? month
    }

    /// Changes whenever a session is saved; the screen reloads on it.
    var dataRevision: Int { statsStore.revision }

    /// The toolbar's title: the month's name.
    var title: String {
        month?.title ?? ""
    }

    func reload() {
        month = HistoryMonth(
            month: monthStart,
            sessions: sessionStore.sessions,
            newBests: statsStore.sessionsWithNewBest(),
        )
    }

    /// A done workout opens its details: the summary strip and a card per
    /// exercise, as on Home. A missed one opens its plan.
    func didTapWorkout(id: UUID) {
        guard let session = sessionStore.session(id: id) else { return }
        switch session.status {
        case .done:
            destination = .workoutDetails(sessionID: session.id)
        case .planned, .missed:
            destination = .workout(session.workout.id, .plannedSession(session.id))
        }
    }
}
