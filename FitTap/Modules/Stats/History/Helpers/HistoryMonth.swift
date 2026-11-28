import SwiftUI

/// One month of History, worked out from the sessions: its title, the
/// totals (workouts done, time trained, workouts missed), and its weeks,
/// newest first, each listing what was done or missed. Planned sessions
/// still ahead aren't history yet and don't appear. The screen only draws
/// what's here.
struct HistoryMonth: Identifiable, Hashable {
    /// The month's first day, at midnight.
    let id: Date
    /// "October", or "October 2025" outside this year.
    let title: String
    let workoutCount: Int
    /// "11h 40m", "45m".
    let time: String
    let missedCount: Int
    let weeks: [HistoryWeek]

    /// - Parameter newBests: Sessions where an exercise beat its best set
    ///   (`StatsStore.sessionsWithNewBest()`).
    init(
        month: Date,
        sessions: [WorkoutSession],
        newBests: Set<UUID> = [],
        today: Date = .now,
        calendar: Calendar = WeekCalendar.calendar,
    ) {
        let start = calendar.dateInterval(of: .month, for: month)?.start ?? month
        id = start
        let sameYear = calendar.isDate(start, equalTo: today, toGranularity: .year)
        title = start.formatted(sameYear ? .dateTime.month(.wide) : .dateTime.month(.wide).year())

        let past = sessions
            .filter { $0.status != .planned && calendar.isDate($0.scheduledFor, equalTo: start, toGranularity: .month) }
            .sorted { Self.day(of: $0) > Self.day(of: $1) }
        let done = past.filter { $0.status == .done }
        workoutCount = done.count
        missedCount = past.count - done.count
        time = Self.formatTotal(done.compactMap(Self.length(of:)).reduce(0, +))

        let byWeek = Dictionary(grouping: past) { WeekCalendar.startOfWeek(containing: Self.day(of: $0)) }
        weeks = byWeek.keys.sorted(by: >).map { monday in
            let sessions = byWeek[monday] ?? []
            let doneCount = sessions.count { $0.status == .done }
            return HistoryWeek(
                id: monday,
                title: Self.weekTitle(from: monday, calendar: calendar),
                count: "\(doneCount) \(doneCount == 1 ? "workout" : "workouts")",
                workouts: sessions.map { Self.item(for: $0, isNewBest: newBests.contains($0.id)) },
            )
        }
    }

    /// When it happened: the day it was started, or its planned day.
    private static func day(of session: WorkoutSession) -> Date {
        session.startedAt ?? session.scheduledFor
    }

    /// Start to finish; nil when either is missing.
    private static func length(of session: WorkoutSession) -> TimeInterval? {
        guard let start = session.startedAt, let end = session.endedAt, end > start else { return nil }
        return end.timeIntervalSince(start)
    }

    private static func item(for session: WorkoutSession, isNewBest: Bool) -> HistoryWorkoutItem {
        let isMissed = session.status == .missed
        let dayText = day(of: session).formatted(.dateTime.weekday(.abbreviated).day())
        return HistoryWorkoutItem(
            id: session.id,
            name: session.workout.name,
            color: session.workout.color.color,
            detail: isMissed ? dayText : "\(dayText) · \(summary(of: session.workout))",
            duration: isMissed ? nil : length(of: session).map { "\(Int(($0 / 60).rounded())) min" },
            isMissed: isMissed,
            isNewBest: isNewBest && !isMissed,
        )
    }

    /// A run with a distance: "5.2 km · 5:23 /km". Anything else: "6
    /// exercises · 21 sets", counting only the sets that were logged.
    private static func summary(of workout: WorkoutTemplate) -> String {
        if workout.type == .cardio,
           let cardio = workout.exercises.compactMap(\.cardio).first(where: { ($0.distanceMeters ?? 0) > 0 }),
           let meters = cardio.distanceMeters {
            let kilometers = meters / 1000
            var text = "\(kilometers.formatted(.number.precision(.fractionLength(0...1)))) km"
            if cardio.duration > 0 {
                let pace = Int((cardio.duration / kilometers).rounded())
                text += " · \(pace / 60):\(String(format: "%02d", pace % 60)) /km"
            }
            return text
        }
        let exercises = workout.exercises.count
        let sets = workout.exercises.reduce(0) { $0 + $1.sets.count { $0.loggedAt != nil } }
        var parts = ["\(exercises) \(exercises == 1 ? "exercise" : "exercises")"]
        if sets > 0 {
            parts.append("\(sets) \(sets == 1 ? "set" : "sets")")
        }
        return parts.joined(separator: " · ")
    }

    /// "11h 40m"; under an hour "45m".
    private static func formatTotal(_ seconds: TimeInterval) -> String {
        let minutes = Int((seconds / 60).rounded())
        guard minutes >= 60 else { return "\(minutes)m" }
        return "\(minutes / 60)h \(minutes % 60)m"
    }

    /// "Oct 27 – Nov 2", or "Oct 20 – 26" inside one month.
    private static func weekTitle(from monday: Date, calendar: Calendar) -> String {
        let sunday = calendar.date(byAdding: .day, value: 6, to: monday) ?? monday
        let start = monday.formatted(.dateTime.month(.abbreviated).day())
        let end = calendar.isDate(monday, equalTo: sunday, toGranularity: .month)
            ? sunday.formatted(.dateTime.day())
            : sunday.formatted(.dateTime.month(.abbreviated).day())
        return "\(start) – \(end)"
    }
}

#if DEBUG
extension HistoryMonth {
    /// This month and last month, from the sample sessions.
    static let samples: [HistoryMonth] = [
        HistoryMonth(month: WeekCalendar.calendar.date(byAdding: .month, value: -1, to: .now)!, sessions: WorkoutSessionData.sessions),
        HistoryMonth(month: .now, sessions: WorkoutSessionData.sessions),
    ]
}
#endif
