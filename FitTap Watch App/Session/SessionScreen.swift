import SwiftUI

/// Working through a workout on the Watch, shown over Home. Its last page
/// closes it: Finish saves the workout, Cancel drops it after asking. The
/// system's ✕ at the top left also closes it, dropping the workout without
/// asking.
struct SessionScreen: View {
    private let onClose: () -> Void
    @State private var screenModel: SessionScreenModel

    /// - Parameter onClose: Called after Finish or Cancel; the owner takes
    ///   the session off the screen.
    init(store: WatchStore, workout: WatchWorkout, onClose: @escaping () -> Void) {
        self.onClose = onClose
        _screenModel = State(initialValue: SessionScreenModel(store: store, workout: workout))
    }

    var body: some View {
        SessionView(
            color: screenModel.color,
            startedAt: screenModel.startedAt,
            exercises: screenModel.exercises,
            checkedText: screenModel.checkedText,
            onChangeSet: screenModel.didChangeSet,
            onPickEffort: screenModel.didPickEffort,
            onTapFinish: {
                screenModel.didTapFinish()
                onClose()
            },
            onTapCancel: onClose,
        )
    }
}
