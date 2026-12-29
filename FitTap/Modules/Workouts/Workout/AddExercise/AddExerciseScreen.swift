import DesignSystem
import NavigatorUI
import SwiftUI

struct AddExerciseScreen: View {
    @State private var screenModel: AddExerciseScreenModel
    @State private var isShowingDiscardAlert = false
    @Environment(\.navigator) private var navigator

    /// `filter` is the chip the list opens on; `amrap` says whether the
    /// mode picker (Default / AMRAP / Superset) is offered.
    init(filter: AddExerciseFilter = .all, amrap: AddExerciseAMRAP = .hidden) {
        _screenModel = State(initialValue: AddExerciseScreenModel(filter: filter, amrap: amrap))
    }

    var body: some View {
        AddExerciseView(
            filter: $screenModel.filter,
            listTitle: screenModel.listTitle,
            exercises: screenModel.exercises,
            selectedIDs: screenModel.selectedExerciseIDs,
            pickNumbers: screenModel.pickNumbers,
            showsModePicker: screenModel.showsModePicker,
            mode: Binding(get: { screenModel.mode }, set: screenModel.selectMode),
            showsCardioChip: screenModel.showsCardioChip,
            addTitle: screenModel.addTitle,
            onToggleExercise: screenModel.toggleExercise,
            onDeleteExercise: screenModel.didSwipeDelete,
            onTapAdd: handleConfirm,
        )
        .bottomSheet(isPresented: $screenModel.isCreatingExercise, height: NewExerciseMetrics.sheetHeight) {
            NewExerciseScreen(
                primaryMuscleGroup: screenModel.filter.muscleGroup,
                onCreate: screenModel.createExercise,
            )
        }
        .appToolbar(
            title: screenModel.toolbarTitle,
            leading: AppToolbarButton(.back, action: handleBack),
            // Creates an exercise the catalog doesn't have.
            trailing: AppToolbarButton(.add, tint: FTColors.yellow, action: screenModel.didTapCreateExercise),
        )
        .appAlert(
            isPresented: $isShowingDiscardAlert,
            title: "Discard selection?",
            message: screenModel.discardMessage,
            confirmTitle: "Discard",
            cancelTitle: "Keep Editing",
            onConfirm: handleClose,
        )
        .appAlert(
            isPresented: $screenModel.isConfirmingDelete,
            title: screenModel.deleteTitle,
            message: screenModel.deleteMessage,
            confirmTitle: "Delete",
            onConfirm: screenModel.confirmDelete,
        )
    }

    private func handleBack() {
        guard !screenModel.selectedExerciseIDs.isEmpty else { return handleClose() }
        isShowingDiscardAlert = true
    }

    private func handleConfirm() {
        // returnToCheckpoint pops back to New Workout itself.
        if let amrap = screenModel.amrapPick {
            return navigator.returnToCheckpoint(WorkoutCheckpoints.addAMRAP, value: amrap)
        }
        let picked = screenModel.pickedExerciseIDs
        guard !picked.isEmpty else { return handleClose() }
        navigator.returnToCheckpoint(WorkoutCheckpoints.addExercises, value: picked)
    }

    private func handleClose() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
