import Foundation
import SwiftUI

/// One dated workout as the Watch needs it: already formatted on the phone,
/// so the Watch never needs the app's models. Shared by both targets.
nonisolated struct WatchWorkout: Codable, Sendable, Hashable, Identifiable {
    /// The session's id on the phone.
    let id: UUID
    let name: String
    /// The workout's color, resolved for dark mode (the Watch is always dark).
    let color: Color.Resolved
    /// The day it's planned for or was done on.
    let day: Date
    let isDone: Bool
    /// What's in it, no time estimate: "3 exercises · 7 sets"; cardio
    /// "30 min · 6 km".
    let summary: String
    /// Its exercises with their sets, in order, to work through on the Watch.
    let exercises: [WatchExercise]
}

nonisolated extension WatchWorkout {
    /// A workout sent before exercises were included has none; it reads as
    /// an empty list rather than failing the whole week.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        color = try container.decode(Color.Resolved.self, forKey: .color)
        day = try container.decode(Date.self, forKey: .day)
        isDone = try container.decode(Bool.self, forKey: .isDone)
        summary = try container.decode(String.self, forKey: .summary)
        exercises = try container.decodeIfPresent([WatchExercise].self, forKey: .exercises) ?? []
    }
}
