import DesignFonts
import SwiftUI

/// One exercise's page of the session: its sets, scrolling under the
/// header. Once every set is done, the effort pills appear below them and
/// the list scrolls up so they're in view. An exercise without sets (cardio)
/// shows its plan in one row.
struct SessionExercisePage: View {
    let exercise: SessionExerciseItem
    /// The workout's colour, behind every row.
    let color: Color
    @Binding var effort: WatchEffort?
    let onChangeSet: (_ setID: UUID, _ status: WatchCompletionButton.Status) -> Void

    /// The last thing in the list, to scroll to.
    private let endID = "end"

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 4) {
                    if exercise.sets.isEmpty {
                        Text(exercise.detail)
                            .font(FTFonts.headlineBold)
                            .foregroundStyle(WatchColors.textPrimary)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(SessionPillBackground(color: color, isChecked: false))
                    }
                    ForEach(exercise.sets) { set in
                        SessionSetRow(number: set.number, title: set.title, status: set.status, color: color) { status in
                            onChangeSet(set.id, status)
                        }
                    }
                    if exercise.asksEffort {
                        SessionEffortPills(selection: $effort)
                            .padding(.top, 2)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                    Color.clear
                        .frame(height: 1)
                        .id(endID)
                }
                .animation(.smooth(duration: 0.3), value: exercise.asksEffort)
            }
            .scrollIndicators(.hidden)
            .onChange(of: exercise.asksEffort) { _, asks in
                guard asks else { return }
                Task {
                    // Once the pills are in the layout, bring them into view.
                    try? await Task.sleep(for: .milliseconds(80))
                    withAnimation(.smooth(duration: 0.35)) {
                        proxy.scrollTo(endID, anchor: .bottom)
                    }
                }
            }
        }
    }
}

#if DEBUG
private struct SessionExercisePagePreviewHost: View {
    @State private var exercise = SessionExerciseItem.samples[0]

    var body: some View {
        // Check every set to bring up the effort pills.
        SessionExercisePage(exercise: exercise, color: .pink, effort: $exercise.effort) { setID, status in
            guard let set = exercise.sets.firstIndex(where: { $0.id == setID }) else { return }
            exercise.sets[set].status = status
        }
    }
}

#Preview("Dark") {
    SessionExercisePagePreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionExercisePagePreviewHost()
        .preferredColorScheme(.light)
}
#endif
