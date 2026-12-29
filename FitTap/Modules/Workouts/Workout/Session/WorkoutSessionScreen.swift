import DesignSystem
import NavigatorUI
import SwiftUI

/// A workout being done, presented as a full-screen cover. No toolbar: the
/// name and a close button sit in the pinned top area instead. Leaving
/// early throws the session away — after asking, once anything is logged;
/// "Finish Workout" marks it done.
struct WorkoutSessionScreen: View {
    @State private var screenModel: WorkoutSessionScreenModel
    @Environment(\.navigator) private var navigator
    @State private var isAskingToUpdateWorkout = false

    init(sessionID: UUID, startedFresh: Bool) {
        _screenModel = State(initialValue: WorkoutSessionScreenModel(sessionID: sessionID, startedFresh: startedFresh))
    }

    var body: some View {
        WorkoutSessionView(
            title: screenModel.title,
            color: screenModel.color.color,
            isConfirmingExit: $screenModel.isConfirmingExit,
            isEditing: $screenModel.isEditing,
            hasLoggedSets: screenModel.hasLoggedSets,
            exitMessage: screenModel.exitMessage,
            progress: screenModel.progress,
            progressTitle: screenModel.progressTitle,
            progressSubtitle: screenModel.progressSubtitle,
            startedAt: screenModel.startedAt,
            heartRate: screenModel.heartRate,
            activeEnergy: screenModel.activeEnergy,
            exercises: $screenModel.exercises,
            catalog: screenModel.catalog,
            previous: screenModel.previous,
            previousRounds: screenModel.previousRounds,
            onTapReps: screenModel.didTapReps,
            onTapWeight: screenModel.didTapWeight,
            onTapDuration: screenModel.didTapDuration,
            onTapDistance: screenModel.didTapDistance,
            onTapSuggestion: screenModel.didTapSuggestion,
            onRemoveExercise: screenModel.removeExercise,
            onTapAddExercise: screenModel.didTapAddExercise,
            onClose: endWorkout,
            onEndWorkout: endWorkout,
            onFinish: finish,
        )
        .navigate(to: $screenModel.destination)
        // The screen stays on while an AMRAP's clock runs: the block is
        // tapped once a round, which is too rarely to keep it awake.
        .task(id: screenModel.amrapRunsUntil) {
            await stayAwake(until: screenModel.amrapRunsUntil)
        }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .navigationCheckpoint(WorkoutCheckpoints.addExercises) { ids in
            screenModel.addExercises(ids)
        }
        .bottomSheet(item: $screenModel.setValuePicker, height: { _ in SetValuePickerMetrics.sheetHeight }) { context in
            SetValuePickerScreen(context: context, onPick: screenModel.applySetValue)
        }
        .appAlert(
            isPresented: $isAskingToUpdateWorkout,
            title: "Update \(screenModel.title)?",
            message: "You changed reps, weights or exercises. Keep them for this session only, or for this session and \(screenModel.title) too?",
            actions: [
                AppAlertAction("This Session") {
                    screenModel.finish()
                    closeFinished()
                },
                AppAlertAction("This Session + \(screenModel.title)") {
                    screenModel.finish(updatingWorkout: true)
                    closeFinished()
                },
            ],
        )
        // The cover's own stack would show an empty bar; the top area replaces it.
        .toolbarVisibility(.hidden, for: .navigationBar)
        .task { screenModel.didAppear() }
        // The Watch finished the workout, or ended it early.
        .onChange(of: screenModel.endedElsewhere) { _, ending in
            switch ending {
            case .finished: closeFinished()
            case .endedEarly: endWorkout()
            case nil: break
            }
        }
    }

    /// Finishes; if the plan changed during the workout, asks first whether
    /// to keep the changes for the workout too.
    private func finish() {
        if screenModel.hasChangedPlan {
            isAskingToUpdateWorkout = true
            return
        }
        screenModel.finish()
        closeFinished()
    }

    private func endWorkout() {
        screenModel.discard()
        close()
    }

    private func close() {
        navigator.dismiss()
    }

    /// Keeps the screen on until `end`, and a minute past it so "Time's
    /// up" is still showing when the user looks; then lets it sleep again.
    /// Pausing or ending the AMRAP restarts this with no end, which lets
    /// the screen sleep at once.
    private func stayAwake(until end: Date?) async {
        guard let end, end > .now else {
            UIApplication.shared.isIdleTimerDisabled = false
            return
        }
        UIApplication.shared.isIdleTimerDisabled = true
        // Cancelled: the run that replaced this one decides from here.
        guard (try? await Task.sleep(for: .seconds(end.timeIntervalSinceNow + 60))) != nil else { return }
        UIApplication.shared.isIdleTimerDisabled = false
    }

    /// A finished workout goes back to where it began — Home or Workouts —
    /// not to the workout it was started from: the stack under the cover
    /// returns to its root as the cover closes.
    private func closeFinished() {
        navigator.parentNavigator?.popAll()
        navigator.dismiss()
    }
}
