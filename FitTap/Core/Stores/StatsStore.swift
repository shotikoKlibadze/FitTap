import FactoryKit
import Foundation

/// What the Stats tab counts, read straight from the logged sets and
/// sessions in the database. Nothing is stored or cached: each call runs an
/// indexed fetch and counts in code, so an edited or failed set is reflected
/// the next time it's asked. One instance for the app (see
/// `Container.statsStore`).
@MainActor
@Observable
final class StatsStore {
    @ObservationIgnored @Injected(\.swiftDataManager) private var database
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore

    /// Changes whenever a session is saved or deleted; readers reload on it.
    var revision: Int { database.sessionsRevision }

    /// Exercises per muscle group in `start..<end`, by each exercise's main
    /// muscle: an exercise counts once per session it was logged in, however
    /// many sets it had (Leg Day with five leg exercises is 5 for Legs).
    /// Biceps and triceps count as Arms. Failed sets count: the effort was
    /// made. Every group is present, at zero if untrained.
    func exercisesPerGroup(from start: Date, to end: Date) -> [BalanceGroup: Int] {
        let muscles = Dictionary(
            exerciseStore.exercises.map { ($0.id, $0.mainMuscleGroup) },
            uniquingKeysWith: { first, _ in first },
        )
        var exercises = Dictionary(uniqueKeysWithValues: BalanceGroup.allCases.map { ($0, Set<SessionExercise>()) })
        for set in database.loggedSets(from: start, to: end) {
            guard let muscle = muscles[set.exerciseID] ?? nil, let group = BalanceGroup(muscle: muscle) else { continue }
            exercises[group, default: []].insert(SessionExercise(sessionID: set.sessionID, exerciseID: set.exerciseID))
        }
        return exercises.mapValues(\.count)
    }

    /// One exercise in one session — what the balance counts.
    private struct SessionExercise: Hashable {
        let sessionID: UUID
        let exerciseID: UUID
    }

    /// Every exercise trained in `start..<end`, most recently trained first:
    /// its best set in the latest session against the session before.
    func progress(from start: Date, to end: Date) -> [ExerciseProgress] {
        let calendar = WeekCalendar.calendar
        let sets = database.loggedSets(from: start, to: end).filter { !$0.failed }
        return Dictionary(grouping: sets, by: \.exerciseID)
            .compactMap { exerciseID, sets -> ExerciseProgress? in
                let byDay = Dictionary(grouping: sets) { calendar.startOfDay(for: $0.loggedAt) }
                let days = byDay.keys.sorted(by: >)
                guard let latestDay = days.first, let latest = best(of: byDay[latestDay] ?? []) else { return nil }
                let previous = days.dropFirst().first.flatMap { best(of: byDay[$0] ?? []) }
                return ExerciseProgress(exerciseID: exerciseID, latest: latest, previous: previous)
            }
            .sorted { $0.latest.loggedAt > $1.latest.loggedAt }
    }

    /// Every session the exercise was logged in, newest first.
    func history(ofExercise id: UUID) -> [ExerciseSessionLog] {
        database.exerciseHistory(exerciseID: id)
    }

    /// Cardio minutes from cardio sessions that ended in `start..<end`.
    func cardioMinutes(from start: Date, to end: Date) -> Int {
        let seconds = database.cardioEntries(from: start, to: end).reduce(0) { $0 + $1.duration }
        return Int((seconds / 60).rounded())
    }

    /// Every cardio effort from cardio sessions that ended in `start..<end`.
    func cardioEntries(from start: Date, to end: Date) -> [LoggedCardio] {
        database.cardioEntries(from: start, to: end)
    }

    /// Every time an exercise beat its best set from all earlier sessions,
    /// oldest first: heavier, or as heavy for more reps, or held longer. An
    /// exercise's first session sets no record; failed sets don't count.
    func newBests() -> [NewBest] {
        let sets = database.loggedSets(from: .distantPast, to: .distantFuture).filter { !$0.failed }
        var records: [NewBest] = []
        for exerciseSets in Dictionary(grouping: sets, by: \.exerciseID).values {
            let bests = Dictionary(grouping: exerciseSets, by: \.sessionID).values
                .compactMap { best(of: $0) }
                .sorted { $0.loggedAt < $1.loggedAt }
            var record: LoggedSet?
            for best in bests {
                if let current = record {
                    guard current.rank < best.rank else { continue }
                    records.append(NewBest(exerciseID: best.exerciseID, sessionID: best.sessionID, set: best, previous: current))
                }
                record = best
            }
        }
        return records.sorted { $0.set.loggedAt < $1.set.loggedAt }
    }

    /// The new bests set in one session.
    func newBests(inSession id: UUID) -> [NewBest] {
        newBests().filter { $0.sessionID == id }
    }

    /// Sessions with at least one new best; History marks them "New best".
    func sessionsWithNewBest() -> Set<UUID> {
        Set(newBests().map(\.sessionID))
    }

    /// The heaviest set, then the most reps, then the longest hold.
    private func best(of sets: [LoggedSet]) -> LoggedSet? {
        sets.max { $0.rank < $1.rank }
    }
}
