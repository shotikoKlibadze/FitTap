import SwiftUI

/// Working through a workout on the Watch, shown over Home while
/// `WatchWorkoutManager` has one running, whichever device started it. Its
/// last page ends it: Finish saves the workout, Cancel drops it after
/// asking. Either way the manager closes it, and Home takes it off the
/// screen.
struct SessionScreen: View {
    @State private var screenModel: SessionScreenModel

    init(workoutManager: WatchWorkoutManager) {
        _screenModel = State(initialValue: SessionScreenModel(workoutManager: workoutManager))
    }

    var body: some View {
        SessionView(
            color: screenModel.color,
            startedAt: screenModel.startedAt,
            exercises: screenModel.exercises,
            checkedText: screenModel.checkedText,
            onChangeSet: screenModel.didChangeSet,
            onPickEffort: screenModel.didPickEffort,
            onTapFinish: screenModel.didTapFinish,
            onTapCancel: screenModel.didTapCancel,
        )
    }
}
