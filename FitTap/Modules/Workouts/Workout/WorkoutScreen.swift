import DesignSystem
import NavigatorUI
import SwiftUI

/// A workout read or edited in place. With an id it opens read-only and
/// "Edit" morphs it into editing, where "Edit" turns into "Cancel"; without
/// one it opens editing a new workout. Opened from a planned session, "Edit"
/// first asks whether to edit the workout or move the session.
struct WorkoutScreen: View {
    /// What confirming the discard alert does.
    private enum Discard {
        /// Back while editing: drop the changes and leave the screen.
        case leave
        /// Cancel: drop the changes and return to reading.
        case stopEditing
    }

    @State private var screenModel: WorkoutScreenModel
    @State private var isShowingDiscardAlert = false
    @State private var isShowingPlannedAlert = false
    @State private var isShowingSaveScopeAlert = false
    @State private var isShowingColorTakenAlert = false
    @State private var pendingDiscard = Discard.leave
    @Environment(\.navigator) private var navigator

    init(workoutID: UUID? = nil, source: WorkoutScreenSource = .library) {
        _screenModel = State(initialValue: WorkoutScreenModel(workoutID: workoutID, source: source))
    }

    /// The one curve for switching between reading and editing.
    private let modeChange = Animation.smooth(duration: 0.4)

    var body: some View {
        WorkoutView(
            isEditing: screenModel.isEditing,
            showsPlanButton: screenModel.showsPlanButton,
            showsStartButton: screenModel.showsStartButton,
            planDayTitle: screenModel.planDayTitle,
            isPlanning: $screenModel.isPlanning,
            planDate: $screenModel.planDate,
            planTitle: screenModel.planTitle,
            today: screenModel.today,
            calendar: screenModel.calendar,
            name: $screenModel.name,
            type: $screenModel.type,
            color: $screenModel.color,
            availableColors: screenModel.availableColors,
            primaryMuscleGroup: $screenModel.primaryMuscleGroup,
            secondaryMuscleGroup: $screenModel.secondaryMuscleGroup,
            exercises: $screenModel.exercises,
            catalog: screenModel.catalog,
            subtitle: screenModel.subtitle,
            stats: screenModel.stats,
            lastDoneText: screenModel.lastDoneText,
            saveTitle: screenModel.saveTitle,
            canSave: screenModel.canSave,
            onTapAddExercise: screenModel.didTapAddExercise,
            onTapReps: screenModel.didTapReps,
            onTapWeight: screenModel.didTapWeight,
            onTapDuration: screenModel.didTapDuration,
            onTapDistance: screenModel.didTapDistance,
            onTapSuggestion: screenModel.didTapSuggestion,
            onRemoveExercise: screenModel.removeExercise,
            onTapAddAMRAPMove: screenModel.didTapAddAMRAPMove,
            onTapSave: handleSave,
            onTapStart: screenModel.didTapStartWorkout,
            onTapPlanDay: handlePlanDay,
            showsDeleteButton: !screenModel.isNew,
            onTapDelete: handleDelete,
            onSavePlan: screenModel.savePlan,
        )
        .navigate(to: $screenModel.destination)
        // The workout can change while this screen sits under another, for
        // instance when an option is adopted on the coach's brief.
        .onChange(of: screenModel.storeRevision) {
            screenModel.storeChanged()
        }
        .navigationCheckpoint(WorkoutCheckpoints.addExercises) { ids in
            screenModel.addExercises(ids)
        }
        .navigationCheckpoint(WorkoutCheckpoints.addAMRAP) { pick in
            screenModel.addAMRAP(pick)
        }
        .bottomSheet(item: $screenModel.setValuePicker, height: { _ in SetValuePickerMetrics.sheetHeight }) { context in
            SetValuePickerScreen(context: context, onPick: screenModel.applySetValue)
        }
        .appToolbar(
            title: screenModel.toolbarTitle,
            leading: AppToolbarButton(.back, action: handleBack),
            trailing: trailingButton,
        )
        .appAlert(
            isPresented: $isShowingDiscardAlert,
            title: screenModel.discardTitle,
            message: screenModel.discardMessage,
            confirmTitle: "Discard",
            cancelTitle: "Keep Editing",
            onConfirm: { discard(pendingDiscard) },
        )
        .appAlert(
            isPresented: $isShowingSaveScopeAlert,
            title: "Save changes to \(screenModel.generalWorkoutName)?",
            message: saveScopeMessage,
            actions: saveScopeActions,
        )
        .appAlert(
            isPresented: $isShowingPlannedAlert,
            title: screenModel.plannedAlertTitle,
            message: screenModel.plannedAlertMessage,
            actions: [
                AppAlertAction("Edit Workout", action: startEditing),
                AppAlertAction("Change Date", action: screenModel.didTapChangeDate),
            ],
        )
        .appAlert(
            isPresented: $isShowingColorTakenAlert,
            title: screenModel.colorTakenTitle,
            message: screenModel.colorTakenMessage,
            actions: [AppAlertAction("OK")],
        )
    }

    private var saveScopeMessage: String {
        let name = screenModel.generalWorkoutName
        return screenModel.isEditingDay
            ? "Change only this day, this day and \(name) too, or keep \(name) as it is and save this as a new workout."
            : "Change \(name) — the days you've planned follow it — or keep it as it is and save this as a new workout."
    }

    /// A planned day: this day, this day and the workout, or new. The
    /// workout on its own: update it, or new.
    private var saveScopeActions: [AppAlertAction] {
        let name = screenModel.generalWorkoutName
        var actions: [AppAlertAction] = []
        if screenModel.isEditingDay {
            actions.append(AppAlertAction("This Day") { save() })
            actions.append(AppAlertAction("This Day + \(name)") { save(everywhere: true) })
        } else {
            actions.append(AppAlertAction("Update \(name)") { save() })
        }
        actions.append(AppAlertAction("Save as New Workout", action: saveAsNew))
        return actions
    }

    /// Saves the edits and morphs back to reading. A color another workout
    /// has is refused: nothing is saved and the alert says so.
    private func save(everywhere: Bool = false) {
        let saved = withAnimation(modeChange) { screenModel.save(everywhere: everywhere) }
        if !saved { isShowingColorTakenAlert = true }
    }

    /// A planned day stays open on its edited self; the workout on its own
    /// is unchanged, so the screen closes. The color is checked as in
    /// `save(everywhere:)`.
    private func saveAsNew() {
        let staysOpen = screenModel.isEditingDay
        let saved = withAnimation(staysOpen ? modeChange : nil) { screenModel.saveAsNew() }
        guard saved else {
            isShowingColorTakenAlert = true
            return
        }
        if !staysOpen { close() }
    }

    /// Reading: "Edit". Editing an existing workout: "Cancel". A new workout
    /// has nothing to return to, so nothing.
    private var trailingButton: AppToolbarButton? {
        if !screenModel.isEditing {
            return AppToolbarButton(title: "Edit", action: handleEdit)
        }
        return screenModel.isNew ? nil : AppToolbarButton(title: "Cancel", action: handleCancel)
    }

    /// A planned session asks first — the user may only want to move it.
    private func handleEdit() {
        guard screenModel.plannedDate == nil else {
            isShowingPlannedAlert = true
            return
        }
        startEditing()
    }

    private func startEditing() {
        withAnimation(modeChange) { screenModel.didTapEdit() }
    }

    /// Plans (or, for a past day, logs) the workout for the sheet's day and
    /// goes back to Home.
    private func handlePlanDay() {
        screenModel.planForDay()
        close()
    }

    /// Deletes the workout or the session (or drops a new one) and leaves —
    /// no confirmation.
    private func handleDelete() {
        screenModel.delete()
        close()
    }

    /// Leaves the screen; while editing, unsaved changes ask first.
    private func handleBack() {
        guard screenModel.isEditing else { return close() }
        confirmDiscard(.leave)
    }

    /// Back to reading; unsaved changes ask first.
    private func handleCancel() {
        confirmDiscard(.stopEditing)
    }

    private func confirmDiscard(_ action: Discard) {
        guard screenModel.hasUnsavedChanges else { return discard(action) }
        pendingDiscard = action
        isShowingDiscardAlert = true
    }

    private func discard(_ action: Discard) {
        switch action {
        case .leave:
            close()
        case .stopEditing:
            withAnimation(modeChange) { screenModel.cancelEditing() }
        }
    }

    /// Editing an existing workout asks first where the change goes (see
    /// `saveScopeActions`); with nothing changed, "Done" just goes back to
    /// reading.
    private func handleSave() {
        if screenModel.isNew {
            guard screenModel.save() else {
                isShowingColorTakenAlert = true
                return
            }
            return close()
        }
        guard screenModel.hasUnsavedChanges else {
            return withAnimation(modeChange) { screenModel.cancelEditing() }
        }
        if screenModel.asksSaveScope {
            isShowingSaveScopeAlert = true
            return
        }
        save()
    }

    private func close() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
