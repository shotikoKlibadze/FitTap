#if DEBUG
import DesignSystem
import NavigatorUI
import SwiftUI

/// Debug only: picks the cloud model for an exercise's coach's brief,
/// pushed from its suggestion card.
struct CoachModelPickerScreen: View {
    @State private var screenModel: CoachModelPickerScreenModel
    @Environment(\.navigator) private var navigator

    init(exerciseID: UUID) {
        _screenModel = State(initialValue: CoachModelPickerScreenModel(exerciseID: exerciseID))
    }

    var body: some View {
        CoachModelPickerView(models: screenModel.models, onPick: screenModel.didPick)
            .navigate(to: $screenModel.destination)
            .appToolbar(
                title: "Compare models",
                leading: AppToolbarButton(.back, action: handleBack),
            )
    }

    private func handleBack() {
        navigator.back()
    }
}
#endif
