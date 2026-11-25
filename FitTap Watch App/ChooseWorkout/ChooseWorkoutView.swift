import SwiftUI

/// Every workout the user has, one row each; tapping one picks it.
struct ChooseWorkoutView: View {
    let workouts: [WatchTemplateItem]
    let onTapWorkout: (UUID) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                if workouts.isEmpty {
                    NoWorkoutsYet()
                        .padding(.top, 4)
                } else {
                    ForEach(workouts) { workout in
                        ChooseWorkoutRow(
                            title: workout.title,
                            dotColor: workout.dotColor,
                            summary: workout.summary,
                        ) {
                            onTapWorkout(workout.id)
                        }
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
    }
}

#if DEBUG
private struct ChooseWorkoutViewPreviewHost: View {
    @State private var picked: UUID?

    var body: some View {
        NavigationStack {
            // Tapping a workout takes it off the list, down to the empty state.
            ChooseWorkoutView(
                workouts: WatchTemplateItem.samples.filter { $0.id != picked },
                onTapWorkout: { picked = $0 },
            )
            .navigationTitle("Choose Workout")
        }
    }
}

#Preview("Dark") {
    ChooseWorkoutViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ChooseWorkoutViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
