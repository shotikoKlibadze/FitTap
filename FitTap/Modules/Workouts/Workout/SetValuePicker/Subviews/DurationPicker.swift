import DesignSystem
import SwiftUI

/// Presets with "Custom…" as the escape hatch: cardio duration in minutes
/// by default, or a hold's time or a run's distance when given its own
/// title, unit and labels. Custom pushes the number entry panel in from the right;
/// its back button pops it out the same way.
struct DurationPicker: View {
    let subtitle: String
    let values: [Double]
    @Binding var selection: Double?
    @Binding var isCustom: Bool
    @Binding var customText: String
    let onSaveCustom: (Double) -> Void
    /// The heading over the presets.
    var title = "Select duration"
    var customTitle = "Custom Duration"
    /// The unit typed in custom entry.
    var customUnit = "min"
    /// Custom entry takes a decimal point (a distance like 5.5 km).
    var allowsDecimal = false
    /// How a preset reads.
    var label: (Double) -> String = { "\(Int($0)) min" }

    @State private var pageWidth: CGFloat = 0

    /// A page travels its own width plus the sheet's side padding, so it
    /// leaves the sheet completely.
    private var travel: CGFloat { pageWidth + SetValuePickerMetrics.horizontalPadding }

    var body: some View {
        ZStack(alignment: .top) {
            if isCustom {
                NumberEntryPanel(
                    title: customTitle,
                    subtitle: subtitle,
                    unit: customUnit,
                    allowsDecimal: allowsDecimal,
                    text: $customText,
                    onSet: onSaveCustom,
                    onDismiss: { setCustom(false) },
                )
                .geometryGroup()
                .transition(.offset(x: travel))
            } else {
                presets
                    .geometryGroup()
                    .transition(.offset(x: -travel))
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pageWidth = $0 }
    }

    private var presets: some View {
        VStack(alignment: .leading, spacing: SetValuePickerMetrics.sectionSpacing) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(FTFonts.title3Semibold)
                    .foregroundStyle(FTColors.textPrimary)
                Text(subtitle)
                    .font(FTFonts.footnote)
                    .foregroundStyle(FTColors.textSecondary)
            }

            ValueGrid(values: values, selection: $selection, cellHeight: SetValuePickerMetrics.gridCellHeight) {
                label($0)
            }

            Spacer(minLength: 0)

            PillButton(title: "Custom…", style: .secondary) { setCustom(true) }
        }
    }

    private func setCustom(_ custom: Bool) {
        withAnimation(.smooth(duration: 0.35)) { isCustom = custom }
    }
}

#if DEBUG
private struct DurationPickerPreviewHost: View {
    @State private var selection: Double? = 30
    @State private var isCustom = false
    @State private var customText = ""

    var body: some View {
        DurationPicker(
            subtitle: "Running",
            values: Array(stride(from: 5, through: 90, by: 5)),
            selection: $selection,
            isCustom: $isCustom,
            customText: $customText,
            onSaveCustom: { value in
                selection = value
                isCustom = false
            },
        )
        .frame(height: SetValuePickerMetrics.contentHeight, alignment: .top)
        .padding(.horizontal, SetValuePickerMetrics.horizontalPadding)
        .frame(maxHeight: .infinity)
        .background(FTColors.sheetSurface)
    }
}

#Preview("Dark") {
    DurationPickerPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    DurationPickerPreviewHost()
        .preferredColorScheme(.light)
}
#endif
