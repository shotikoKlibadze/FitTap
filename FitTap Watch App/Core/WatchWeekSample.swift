#if DEBUG
import SwiftUI

extension WatchWeek {
    /// A made-up week around today, for looking at the Watch app in the
    /// simulator, where no phone sends one: workouts done earlier in the
    /// week, one missed on Tuesday, the rest still planned, and six workouts
    /// to add (`WatchWorkoutTemplate.samples`), each one on a day of this week.
    static var sample: WatchWeek {
        let calendar = WeekCalendar.calendar
        let today = calendar.startOfDay(for: .now)
        let monday = WeekCalendar.startOfWeek(containing: today)
        let templates = WatchWorkoutTemplate.samples
        // One entry per workout, in order: its day of the week (0 = Monday),
        // and whether it gets done once that day has passed.
        let plan: [(Int, Bool)] = [(0, true), (1, false), (2, true), (3, true), (4, true), (6, true)]
        let workouts = zip(templates, plan).map { template, entry in
            let day = calendar.date(byAdding: .day, value: entry.0, to: monday)!
            return WatchWorkout(
                id: UUID(),
                name: template.name,
                color: template.color,
                day: day,
                isDone: entry.1 && day < today,
                summary: template.summary,
                exercises: template.exercises,
            )
        }
        return WatchWeek(workouts: workouts, templates: templates)
    }
}
#endif
