import SwiftUI

/// A workout in progress: a header that stays put, with the current
/// exercise's sets under it. Swiping sideways moves between exercises — only
/// the sets slide; the header's name fades to the new exercise. Finishing an
/// exercise moves on to the next by itself. The last page asks whether to
/// finish the workout.
struct SessionView: View {
    /// The workout's own colour: the name, the timer, the finished bars and
    /// the set rows take it.
    let color: Color
    let startedAt: Date
    let exercises: [SessionExerciseItem]
    /// "6 of 7 sets checked".
    let checkedText: String
    let onChangeSet: (_ exerciseID: UUID, _ setID: UUID, _ status: WatchCompletionButton.Status) -> Void
    let onPickEffort: (_ exerciseID: UUID, _ effort: WatchEffort?) -> Void
    let onTapFinish: () -> Void
    let onTapCancel: () -> Void

    /// The exercise in view; one past the last is the finish page.
    @State private var page = 0

    var body: some View {
        VStack(spacing: 6) {
            SessionHeader(
                pageID: page,
                title: currentExercise?.name ?? "All done?",
                color: color,
                startedAt: startedAt,
                progress: progress,
            )
            // Below the header, never behind it: each page clips its own
            // sets at its top edge as they scroll.
            TabView(selection: $page) {
                ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                    SessionExercisePage(
                        exercise: exercise,
                        color: color,
                        effort: Binding(
                            get: { exercise.effort },
                            set: { onPickEffort(exercise.id, $0) },
                        ),
                        onChangeSet: { setID, status in onChangeSet(exercise.id, setID, status) },
                    )
                    .tag(index)
                }
                SessionFinishPage(
                    checkedText: checkedText,
                    onTapFinish: onTapFinish,
                    onTapCancel: onTapCancel,
                )
                .tag(exercises.count)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .onChange(of: exercises.map(\.isComplete)) { old, new in
            // The exercise in view was just finished: last set checked, or
            // its effort picked.
            let finished = page
            guard new.indices.contains(finished), new[finished], !(old.indices.contains(finished) && old[finished]) else { return }
            Task {
                // A moment to see the pick land before the page moves.
                try? await Task.sleep(for: .milliseconds(500))
                // Still there and still finished: a pick taken back, or a
                // swipe away in the meantime, cancels the move.
                guard page == finished, exercises.indices.contains(finished), exercises[finished].isComplete else { return }
                withAnimation(.smooth(duration: 0.35)) {
                    page = finished + 1
                }
            }
        }
    }

    /// One bar per exercise: finished ones green (red with a failed set),
    /// the one in view bright, the rest gray.
    private var progress: [SessionProgressBar.Segment] {
        exercises.enumerated().map { index, exercise in
            if exercise.isChecked {
                return exercise.sets.contains { $0.status == .failed } ? .failed : .done
            }
            return index == page ? .current : .open
        }
    }

    private var currentExercise: SessionExerciseItem? {
        exercises.indices.contains(page) ? exercises[page] : nil
    }
}

#if DEBUG
private struct SessionViewPreviewHost: View {
    @State private var exercises = SessionExerciseItem.samples
    @State private var note: String?

    var body: some View {
        SessionView(
            color: .pink,
            startedAt: .now,
            exercises: exercises,
            checkedText: note ?? "\(exercises.flatMap(\.sets).count { $0.status != .open }) of \(exercises.flatMap(\.sets).count) sets checked",
            onChangeSet: { exerciseID, setID, status in
                guard
                    let exercise = exercises.firstIndex(where: { $0.id == exerciseID }),
                    let set = exercises[exercise].sets.firstIndex(where: { $0.id == setID })
                else { return }
                exercises[exercise].sets[set].status = status
            },
            onPickEffort: { exerciseID, effort in
                guard let exercise = exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
                exercises[exercise].effort = effort
            },
            onTapFinish: { note = "Finished" },
            onTapCancel: { note = "Cancelled" },
        )
    }
}

#Preview("Dark") {
    SessionViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
