import SwiftUI

/// A `WatchWorkoutTemplate` reduced to what its row in the workout picker draws.
struct WatchTemplateItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let dotColor: Color
    let summary: String

    init(template: WatchWorkoutTemplate) {
        id = template.id
        title = template.name
        dotColor = Color(template.color)
        summary = template.summary
    }
}

#if DEBUG
extension WatchTemplateItem {
    static let samples = WatchWorkoutTemplate.samples.map { WatchTemplateItem(template: $0) }
}

extension WatchWorkoutTemplate {
    /// Six workouts with their exercises; each summary is counted from them.
    static let samples: [WatchWorkoutTemplate] = {
        // Name, sets, reps, the load as a set shows it, and its unit.
        let lifts: [(String, Int, Int, String, String)] = [
            ("Bench Press", 4, 8, "20", " kg /side"),
            ("Lat Pulldown", 4, 10, "45", " kg"),
            ("Squat", 4, 6, "40", " kg /side"),
            ("Shoulder Press", 3, 10, "14", " kg"),
            ("Cable Fly", 3, 12, "25", " kg"),
            ("Pull-Up", 3, 8, "BW", ""),
            ("Crunch", 3, 15, "BW", ""),
        ]
        // Name, color, and how many of the lifts it takes (none: a run).
        let entries: [(String, Color, Int)] = [
            ("Full body", .blue, 7),
            ("Pull", .purple, 4),
            ("Chest + Abs", .pink, 5),
            ("Run", .mint, 0),
            ("Back + Abs", .orange, 5),
            ("Legs", .yellow, 3),
        ]
        var darkMode = EnvironmentValues()
        darkMode.colorScheme = .dark
        return entries.map { name, color, count in
            let picked = lifts.prefix(count)
            let exercises = count == 0
                ? [WatchExercise(id: UUID(), name: "Running", detail: "30 min · 6 km", sets: [])]
                : picked.map { name, sets, reps, load, unit in
                    WatchExercise(
                        id: UUID(),
                        name: name,
                        detail: "\(sets) × \(reps) · \(load)\(unit)",
                        sets: (0..<sets).map { _ in WatchSet(id: UUID(), title: "\(reps) × \(load)") },
                    )
                }
            let summary = count == 0
                ? "30 min · 6 km"
                : "\(count) exercises · \(picked.reduce(0) { $0 + $1.1 }) sets"
            return WatchWorkoutTemplate(
                id: UUID(),
                name: name,
                color: color.resolve(in: darkMode),
                summary: summary,
                exercises: exercises,
            )
        }
    }()
}
#endif
