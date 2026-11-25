import DesignFonts
import SwiftUI

/// A workout before it's added to a day: its one-line summary, each
/// exercise with what's planned for it, and "Add Workout" at the end.
struct WorkoutDetailView: View {
    /// "3 exercises · 7 sets".
    let summary: String
    let exercises: [WatchExercise]
    let onTapAdd: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text(summary)
                    .font(FTFonts.footnote)
                    .foregroundStyle(WatchColors.textSecondary)
                    // In line with the rows' text.
                    .padding(.horizontal, 12)
                ForEach(exercises) { exercise in
                    WorkoutDetailRow(name: exercise.name, detail: exercise.detail)
                }
                WatchPillButton(title: "Add Workout", action: onTapAdd)
                    .padding(.horizontal)
                    .padding(.top, 4)
            }
        }
        .scrollIndicators(.hidden)
    }
}

#if DEBUG
private struct WorkoutDetailViewPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        NavigationStack {
            WorkoutDetailView(
                summary: taps == 0 ? "3 exercises · 7 sets" : "Added \(taps)",
                exercises: WatchExercise.samples,
                onTapAdd: { taps += 1 },
            )
            .navigationTitle("Push Day")
        }
    }
}

#Preview("Dark") {
    WorkoutDetailViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutDetailViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
