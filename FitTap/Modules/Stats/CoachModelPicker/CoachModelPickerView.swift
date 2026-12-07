#if DEBUG
import DesignSystem
import SwiftUI

/// Three buttons, one per cloud model, under a line that says what
/// picking one does. Debug only. The title is in the toolbar.
struct CoachModelPickerView: View {
    let models: [CoachCloudModelChoice]
    let onPick: (CoachCloudModelChoice) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Each model writes the brief for this exercise from the same sessions. Open one, come back, open the next.")
                .font(FTFonts.subheadline)
                .foregroundStyle(FTColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 12) {
                ForEach(models, id: \.self) { model in
                    PillButton(title: model.title, style: .secondary) { onPick(model) }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(FTColors.background)
    }
}

private struct CoachModelPickerViewPreviewHost: View {
    @State private var picked: CoachCloudModelChoice?

    var body: some View {
        CoachModelPickerView(models: CoachCloudModelChoice.allCases) { picked = $0 }
            .overlay(alignment: .bottom) {
                Text(picked.map { "Picked \($0.title)" } ?? "Nothing picked")
                    .font(FTFonts.footnote)
                    .foregroundStyle(FTColors.textSecondary)
                    .padding()
            }
    }
}

#Preview("Dark") {
    CoachModelPickerViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    CoachModelPickerViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
