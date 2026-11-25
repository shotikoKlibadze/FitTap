import Foundation
import SwiftUI

/// One of the user's workouts as the Watch lists it when adding one to a
/// day, with its exercises for the details screen: already formatted on the
/// phone. Shared by both targets.
nonisolated struct WatchWorkoutTemplate: Codable, Sendable, Hashable, Identifiable {
    /// The workout's id on the phone.
    let id: UUID
    let name: String
    /// The workout's color, resolved for dark mode (the Watch is always dark).
    let color: Color.Resolved
    /// What's in it, no time estimate: "3 exercises · 7 sets"; cardio
    /// "30 min · 6 km".
    let summary: String
    /// Its exercises, in the workout's order.
    let exercises: [WatchExercise]
}

nonisolated extension WatchWorkoutTemplate {
    /// A workout sent before exercises were included has none; it reads as
    /// an empty list rather than failing the whole week.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        color = try container.decode(Color.Resolved.self, forKey: .color)
        summary = try container.decode(String.self, forKey: .summary)
        exercises = try container.decodeIfPresent([WatchExercise].self, forKey: .exercises) ?? []
    }
}
