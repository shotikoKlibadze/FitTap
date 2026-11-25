import Foundation

/// What the iPhone hands the Watch: the workouts of this week and next, so
/// the Watch still has the right week for a while after Monday comes round
/// without the phone, and the user's own workouts to add to a day. The Watch
/// works out today, the week and planned vs missed from its own clock; the
/// phone only says what's on which day.
///
/// Shared by both targets (the Watch target includes this file from the
/// iPhone folder). It travels as JSON in the WatchConnectivity application
/// context under `contextKey`, which always holds just the latest copy.
nonisolated struct WatchWeek: Codable, Sendable, Equatable {
    /// The dated workouts of this week and next.
    var workouts: [WatchWorkout]
    /// Every workout the user has, in the phone's order.
    var templates: [WatchWorkoutTemplate]

    init(workouts: [WatchWorkout], templates: [WatchWorkoutTemplate] = []) {
        self.workouts = workouts
        self.templates = templates
    }

    /// A week sent before the workout list existed has no `templates`; it
    /// reads as none rather than failing.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        workouts = try container.decode([WatchWorkout].self, forKey: .workouts)
        templates = try container.decodeIfPresent([WatchWorkoutTemplate].self, forKey: .templates) ?? []
    }

    static let contextKey = "week"
    /// When the phone sent it. Its only job is to make every send differ:
    /// WatchConnectivity doesn't transmit a context identical to the last
    /// one, so a Watch that lost its copy (the app reinstalled) would
    /// otherwise never get the same week again.
    static let sentAtKey = "sentAt"
    static let empty = WatchWeek(workouts: [])
}
