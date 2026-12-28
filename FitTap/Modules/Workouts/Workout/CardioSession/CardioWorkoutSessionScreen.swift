import DesignSystem
import NavigatorUI
import SwiftUI
import UIKit

/// A cardio workout being done, presented as a full-screen cover: the run
/// screen, watched from a phone standing on the treadmill. No toolbar: the
/// name and a close button sit in the pinned top area instead. The ✕ asks
/// before throwing the run away; "Finish Run" saves it.
///
/// While it shows, the phone doesn't dim or lock: nobody touches it for
/// half an hour, and it has to stay readable.
struct CardioWorkoutSessionScreen: View {
    @State private var screenModel: CardioWorkoutSessionScreenModel
    @Environment(\.navigator) private var navigator

    init(sessionID: UUID, startedFresh: Bool) {
        _screenModel = State(initialValue: CardioWorkoutSessionScreenModel(sessionID: sessionID, startedFresh: startedFresh))
    }

    var body: some View {
        CardioWorkoutSessionView(
            title: screenModel.title,
            color: screenModel.color.color,
            isConfirmingExit: $screenModel.isConfirmingExit,
            heartRate: screenModel.heartRate,
            zone: screenModel.zone,
            zoneCount: screenModel.zoneCount,
            gaugePosition: screenModel.gaugePosition,
            zoneEnteredAt: screenModel.zoneEnteredAt,
            zoneRows: screenModel.zoneRows,
            activeEnergy: screenModel.activeEnergyText,
            speed: screenModel.speedText,
            distance: screenModel.distanceText,
            startedAt: screenModel.startedAt,
            onEndWorkout: endWorkout,
            onFinish: finish,
        )
        // The cover's own stack would show an empty bar; the top area replaces it.
        .toolbarVisibility(.hidden, for: .navigationBar)
        .task { screenModel.didAppear() }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        // The Watch finished the workout, or ended it early.
        .onChange(of: screenModel.endedElsewhere) { _, ending in
            switch ending {
            case .finished: closeFinished()
            case .endedEarly: endWorkout()
            case nil: break
            }
        }
    }

    private func finish() {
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

    /// A finished run goes back to where it began — Home or Workouts — not
    /// to the workout it was started from: the stack under the cover
    /// returns to its root as the cover closes.
    private func closeFinished() {
        navigator.parentNavigator?.popAll()
        navigator.dismiss()
    }
}
