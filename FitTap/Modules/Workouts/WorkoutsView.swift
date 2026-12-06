import DesignSystem
import SwiftUI

/// The workouts grid under the navigation bar's large title; the bar's
/// fade comes in once the title has shrunk (`largeTitleFade()`).
struct WorkoutsView: View {
    let workouts: [WorkoutCardItem]
    let onTapNewWorkout: () -> Void
    let onTapWorkout: (UUID) -> Void

    var body: some View {
        // The title is the navigation bar's large title, set on the Screen.
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                AddButton(title: "New workout", action: onTapNewWorkout)
                    .aspectRatio(1, contentMode: .fit)
                ForEach(workouts) { workout in
                    WorkoutCard(
                        title: workout.title,
                        summary: workout.summary,
                        icon: Image(systemName: workout.iconName),
                        color: workout.color,
                        muscleLabels: workout.muscleLabels,
                    ) {
                        onTapWorkout(workout.id)
                    }
                }
            }
            .padding(.top)
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        .largeTitleFade()
        .background(FTColors.background)
    }
}

#if DEBUG
private struct WorkoutsViewPreviewHost: View {
    var body: some View {
        NavigationStack {
            WorkoutsView(workouts: WorkoutCardItem.samples, onTapNewWorkout: {}, onTapWorkout: { _ in })
                .navigationTitle("Workouts")
                .navigationBarTitleDisplayMode(.large)
        }
    }
}
#Preview("Dark") {
    WorkoutsViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutsViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
