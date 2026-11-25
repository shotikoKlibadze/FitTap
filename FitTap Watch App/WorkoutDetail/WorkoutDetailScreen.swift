import SwiftUI

/// One workout's details, pushed from the picker: what's in it, and the
/// button that adds it to the day.
struct WorkoutDetailScreen: View {
    private let onAdded: () -> Void
    @State private var screenModel: WorkoutDetailScreenModel

    /// - Parameter onAdded: Called once the workout was added to `day`; the
    ///   owner then goes back to Home.
    init(store: WatchStore, template: WatchWorkoutTemplate, day: Date, onAdded: @escaping () -> Void) {
        self.onAdded = onAdded
        _screenModel = State(initialValue: WorkoutDetailScreenModel(store: store, template: template, day: day))
    }

    var body: some View {
        WorkoutDetailView(
            summary: screenModel.summary,
            exercises: screenModel.exercises,
            onTapAdd: {
                screenModel.didTapAdd()
                onAdded()
            },
        )
        .navigationTitle(screenModel.title)
    }
}
