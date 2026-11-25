import SwiftUI

/// This week on the Watch: the strip of seven days, then the selected day —
/// its workout with a Start button while it isn't done, or "No workout" with
/// an Add button when the day can take one. A planned workout swipes left
/// to delete.
struct HomeView: View {
    let days: [WatchStripDay]
    let dayTitle: String
    /// The empty day shows "Add Workout".
    let canAddWorkout: Bool
    let workouts: [WatchWorkoutItem]
    let onSelectDay: (Date) -> Void
    let onTapStart: (UUID) -> Void
    let onTapAddWorkout: () -> Void
    let onDeleteWorkout: (UUID) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                WeekStripRow(days: days, onSelect: onSelectDay)
                if workouts.isEmpty {
                    NoWorkoutDay(dayTitle: dayTitle)
                    if canAddWorkout {
                        WatchAddButton(title: "Add Workout", action: onTapAddWorkout)
                            .padding(.horizontal)
                    }
                } else {
                    ForEach(workouts) { workout in
                        WatchWorkoutCard(
                            title: workout.title,
                            dotColor: workout.dotColor,
                            status: workout.status,
                            summary: workout.summary,
                        )
                        .swipeActions(edge: .trailing) {
                            if workout.canDelete {
                                Button(role: .destructive) {
                                    onDeleteWorkout(workout.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                        // Just the icon; "Delete" stays for VoiceOver.
                                        .labelStyle(.iconOnly)
                                }
                            }
                        }
                        if workout.canStart {
                            WatchPillButton(title: "Start Workout") {
                                onTapStart(workout.id)
                            }
                            .padding(.horizontal
                            )
                        }
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        // Swipe actions on the workout card: closed by scrolling or a tap
        // elsewhere.
        .swipeActionsContainer()
    }
}

#if DEBUG
private struct HomeViewPreviewHost: View {
    @State private var selected = WatchStripDay.samples[1].id

    var body: some View {
        let days = WatchStripDay.samples.map { day in
            var day = day
            day.isSelected = day.id == selected
            return day
        }
        let hasWorkout = days.first { $0.id == selected }?.status.hasWorkout ?? false
        NavigationStack {
            HomeView(
                days: days,
                dayTitle: "Today",
                canAddWorkout: !hasWorkout,
                workouts: hasWorkout ? WatchWorkoutItem.samples : [],
                onSelectDay: { selected = $0 },
                onTapStart: { _ in },
                onTapAddWorkout: {},
                onDeleteWorkout: { _ in },
            )
        }
    }
}

#Preview("Dark") {
    HomeViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    HomeViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
