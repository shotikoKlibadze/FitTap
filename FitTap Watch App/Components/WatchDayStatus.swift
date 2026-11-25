/// What sits on a day — the same states as the iPhone's week strip.
enum WatchDayStatus: Hashable {
    /// Today or a later day with nothing planned.
    case free
    /// A past day with nothing logged.
    case passed
    /// A workout planned for today or later.
    case planned
    /// A logged workout.
    case done
    /// Planned, never logged, and the day has passed.
    case missed

    var hasWorkout: Bool {
        switch self {
        case .planned, .done, .missed: true
        case .free, .passed: false
        }
    }
}
