import FactoryKit
import Foundation

/// Every finished cardio session, newest first, one row each: the
/// exercise, the day and a run's distance, and how long it took. Only
/// sessions of a cardio workout count; a run inside a strength workout
/// isn't listed. Opened from the Cardio card on Stats.
@MainActor
@Observable
final class CardioSessionsScreenModel {
    private(set) var items: [CardioSessionItem] = []
    var destination: CardioSessionsScreenDestination?

    @ObservationIgnored @Injected(\.statsStore) private var statsStore
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore

    /// Changes whenever a session is saved; the screen reloads on it.
    var dataRevision: Int { statsStore.revision }

    func reload() {
        items = statsStore.cardioEntries(from: .distantPast, to: .distantFuture)
            .sorted { $0.date > $1.date }
            .map(item)
    }

    /// A row opens its workout's details.
    func didTapSession(id: UUID) {
        guard let item = items.first(where: { $0.id == id }) else { return }
        destination = .workoutDetails(sessionID: item.sessionID)
    }

    // MARK: - Mapping

    private func item(_ entry: LoggedCardio) -> CardioSessionItem {
        let day = entry.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        let distance: String? = entry.distanceMeters.flatMap { meters in
            meters > 0 ? (meters / 1000).formatted(.number.precision(.fractionLength(0...2))) + " km" : nil
        }
        return CardioSessionItem(
            id: entry.id,
            sessionID: entry.sessionID,
            name: exerciseStore.exercise(id: entry.exerciseID)?.name ?? "Cardio",
            detail: [day, distance].compactMap(\.self).joined(separator: " · "),
            total: Self.total(entry.duration),
        )
    }

    /// "45 min", or "1 h 30 min" from an hour up.
    private static func total(_ seconds: TimeInterval) -> String {
        let minutes = Int((seconds / 60).rounded())
        guard minutes >= 60 else { return "\(minutes) min" }
        let rest = minutes % 60
        return rest == 0 ? "\(minutes / 60) h" : "\(minutes / 60) h \(rest) min"
    }
}
