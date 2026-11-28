import Foundation
import SwiftUI

/// A workout in progress as both devices see it: its exercises and sets with
/// the iPhone session's own ids, which sets are checked, and how each
/// exercise felt. The iPhone sends it to the Watch when a live workout links
/// up, and again whenever the list of exercises changes; the Watch keeps one
/// as the state of its session screen. Shared by both targets.
///
/// Sets and exercises are named by id here, unlike `WatchSessionResult`:
/// during a live workout the phone can add or reorder exercises, and
/// positions would stop matching.
nonisolated struct LiveWorkoutSnapshot: Codable, Sendable, Hashable {
    /// The FitTap session being worked through.
    let sessionID: UUID
    let name: String
    let color: Color.Resolved
    let startedAt: Date
    /// In order, each with its sets in order.
    var exercises: [WatchExercise]
    /// Checked sets by set id. A set that isn't here is open.
    var states: [UUID: WatchSessionResult.SetState] = [:]
    /// Efforts by exercise id, as the phone's `Effort` raw value ("easy",
    /// "medium", "hard").
    var efforts: [UUID: String] = [:]

    func state(ofSet id: UUID) -> WatchSessionResult.SetState {
        states[id] ?? .open
    }

    /// Exercise ids, each with its set ids, in order. Two snapshots with the
    /// same layout differ only in what's checked or rated.
    var layout: [[UUID]] {
        exercises.map { [$0.id] + $0.sets.map(\.id) }
    }

    /// What the Watch hands the phone at the end when the live link is
    /// down: every exercise in this snapshot's order, by position.
    func result(endedAt: Date, healthKitWorkoutID: UUID?) -> WatchSessionResult {
        WatchSessionResult(
            sessionID: sessionID,
            startedAt: startedAt,
            endedAt: endedAt,
            exercises: exercises.map { exercise in
                WatchSessionResult.Exercise(
                    sets: exercise.sets.map { state(ofSet: $0.id) },
                    effort: efforts[exercise.id],
                )
            },
            healthKitWorkoutID: healthKitWorkoutID,
        )
    }
}
