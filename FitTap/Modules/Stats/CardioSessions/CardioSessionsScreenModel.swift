import FactoryKit
import Foundation

/// Every finished cardio session, newest first, grouped by month. A run's
/// card leads with its distance and gives its time; a session with no
/// distance leads with its time. Only sessions of a cardio workout count;
/// a run inside a strength workout isn't listed. Opened from the Cardio
/// card on Stats.
@MainActor
@Observable
final class CardioSessionsScreenModel {
    private(set) var sections: [CardioMonthSection] = []
    var destination: CardioSessionsScreenDestination?

    @ObservationIgnored @Injected(\.statsStore) private var statsStore
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore

    /// Changes whenever a session is saved; the screen reloads on it.
    var dataRevision: Int { statsStore.revision }

    func reload() {
        let calendar = Calendar.current
        let entries = statsStore.cardioEntries(from: .distantPast, to: .distantFuture)
            .sorted { $0.date > $1.date }
        let months = Dictionary(grouping: entries) {
            calendar.dateInterval(of: .month, for: $0.date)?.start ?? $0.date
        }
        sections = months.keys.sorted(by: >).map { month in
            section(month: month, entries: months[month] ?? [], calendar: calendar)
        }
    }

    /// A card opens its workout's details.
    func didTapSession(id: UUID) {
        let items = sections.flatMap(\.items)
        guard let item = items.first(where: { $0.id == id }) else { return }
        destination = .workoutDetails(sessionID: item.sessionID)
    }

    // MARK: - Mapping

    private func section(month: Date, entries: [LoggedCardio], calendar: Calendar) -> CardioMonthSection {
        let sameYear = calendar.isDate(month, equalTo: .now, toGranularity: .year)
        let title = sameYear
            ? month.formatted(.dateTime.month(.wide))
            : month.formatted(.dateTime.month(.wide).year())
        let meters = entries.compactMap(\.distanceMeters).reduce(0, +)
        let count = entries.count == 1 ? "1 session" : "\(entries.count) sessions"
        let summary = meters > 0 ? "\(count) · \(Self.kilometres(meters, digits: 1...1)) km" : count
        return CardioMonthSection(id: month, title: title, summary: summary, items: entries.map(item))
    }

    private func item(_ entry: LoggedCardio) -> CardioSessionItem {
        let name = exerciseStore.exercise(id: entry.exerciseID)?.name ?? "Cardio"
        let day = entry.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        let subtitle = "\(name) · \(day)"
        if let meters = entry.distanceMeters, meters > 0 {
            return CardioSessionItem(
                id: entry.id,
                sessionID: entry.sessionID,
                headline: Self.kilometres(meters, digits: 2...2),
                headlineUnit: "km",
                subtitle: subtitle,
                time: Self.clock(entry.duration),
                isRun: true,
            )
        }
        let minutes = Int((entry.duration / 60).rounded())
        return CardioSessionItem(
            id: entry.id,
            sessionID: entry.sessionID,
            headline: "\(minutes)",
            headlineUnit: "min",
            subtitle: subtitle,
            time: nil,
            isRun: false,
        )
    }

    /// "7.50", or "43.3" with one digit.
    private static func kilometres(_ meters: Double, digits: ClosedRange<Int>) -> String {
        (meters / 1000).formatted(.number.precision(.fractionLength(digits)))
    }

    /// "59:15", or "1:02:15" from an hour up.
    private static func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        let hours = total / 3600
        let minutes = total % 3600 / 60
        let rest = total % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, rest)
            : String(format: "%d:%02d", minutes, rest)
    }
}
