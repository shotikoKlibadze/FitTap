import SwiftUI

/// A chip that picks one option from a list. Empty, it's a dashed chip with
/// the placeholder ("Primary Muscle"); chosen, a filled chip sized to the
/// chosen title. Tapped, the chip itself grows in place into a fixed-size
/// list that scrolls when the options overflow and floats over whatever
/// sits below — the chip's slot in the layout never changes. Choosing closes
/// it; choosing the selected option again clears it.
public struct ChipPicker<Option: Hashable>: View {
    let placeholder: String
    let options: [Option]
    @Binding var selection: Option?
    let title: (Option) -> String
    var style: ChipPickerStyle = .field
    /// A glyph ahead of the chosen title on the closed chip; nil for none.
    var icon: (Option) -> Image? = { _ in nil }
    /// Choices whose closed chip is filled green with off-white text — a
    /// choice that switches something on, not just a value.
    var isAccented: (Option) -> Bool = { _ in false }
    var openWidth: CGFloat = 200
    var openHeight: CGFloat = 220

    public init(
        placeholder: String,
        options: [Option],
        selection: Binding<Option?>,
        title: @escaping (Option) -> String,
        style: ChipPickerStyle = .field,
        icon: @escaping (Option) -> Image? = { _ in nil },
        isAccented: @escaping (Option) -> Bool = { _ in false },
        openWidth: CGFloat = 200,
        openHeight: CGFloat = 220,
    ) {
        self.placeholder = placeholder
        self.options = options
        _selection = selection
        self.title = title
        self.style = style
        self.icon = icon
        self.isAccented = isAccented
        self.openWidth = openWidth
        self.openHeight = openHeight
    }

    @State private var isOpen = false
    /// The solid raised fill. On from the moment it opens until the close
    /// has finished, so the shrinking card never turns see-through.
    @State private var isRaised = false
    @State private var chipSize: CGSize = .zero

    private var chipHeight: CGFloat { style.height }
    /// The chosen option is an accented one: the closed chip turns green.
    private var isAccentedChoice: Bool {
        selection.map(isAccented) ?? false
    }
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: isOpen ? 20 : chipHeight / 2, style: .continuous)
    }

    public var body: some View {
        // The invisible chip holds the slot; the visible one floats on top.
        chipLabel
            .hidden()
            .onGeometryChange(for: CGSize.self) { $0.size } action: { chipSize = $0 }
            .overlay(alignment: .topLeading) { card }
            .zIndex(isOpen ? 1 : 0)
    }

    private var chipLabel: some View {
        HStack(spacing: 6) {
            if let icon = selection.flatMap(icon) {
                icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
            }
            Text(selection.map(title) ?? placeholder)
                .font(selection == nil ? FTFonts.subheadline : FTFonts.subheadlineSemibold)
                .lineLimit(1)
                .fixedSize()
        }
        .foregroundStyle(labelColor)
        .padding(.horizontal, 14)
        .frame(height: chipHeight)
    }

    private var labelColor: Color {
        if selection == nil { return FTColors.textSecondary }
        // The green fill stays dark in both modes.
        return isAccentedChoice ? FTCoreColors.offWhite : FTColors.textPrimary
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isOpen {
                header
                list
            } else {
                chipLabel
                    .transition(.opacity)
            }
        }
        .frame(
            width: isOpen ? openWidth : chipSize.width,
            height: isOpen ? openHeight : chipSize.height,
            alignment: .topLeading,
        )
        .clipShape(shape)
        .background {
            ZStack {
                shape.fill(selection == nil ? Color.clear : style.fill)
                if isRaised {
                    shape.fill(FTColors.surface)
                }
                // Over the raised fill, so it fades with the open and the
                // close instead of popping in when the close has finished.
                shape.fill(FTColors.green)
                    .opacity(isAccentedChoice && !isOpen ? 1 : 0)
            }
            // Same shadow as `elevatedSurface(in:)`, read from its level so
            // the open picker and the cards never drift apart.
            .shadow(
                color: isOpen ? FTColors.elevatedSurfaceShadow : .clear,
                radius: SurfaceElevation.regular.shadowRadius,
                x: 0,
                y: SurfaceElevation.regular.shadowOffset,
            )
        }
        .overlay { border }
        .contentShape(shape)
        // Tap-to-open only while closed — open, the rows own every tap.
        .gesture(TapGesture().onEnded(open), including: isOpen ? .subviews : .all)
        .onTapOutside { if isOpen { close() } }
    }

    @ViewBuilder
    private var border: some View {
        if isOpen {
            shape.strokeBorder(FTColors.elevatedSurfaceHairline, lineWidth: 0.5)
        } else if selection == nil {
            shape.strokeBorder(FTColors.separator, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(placeholder)
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
                .padding(.horizontal, 14)
                .frame(height: 40)
            Rectangle()
                .fill(FTColors.divider)
                .frame(height: 1)
                .padding(.horizontal, 10)
        }
        .transition(.opacity)
    }

    private var list: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(options, id: \.self) { option in
                    ChipPickerRow(title: title(option), isSelected: option == selection) {
                        choose(option)
                    }
                }
            }
            .padding(.vertical, 4)
        }
        // The list is cut off by the fixed box, so the indicator shows and
        // flashes on open to say there's more below.
        .scrollIndicators(.visible)
        .scrollIndicatorsFlash(onAppear: true)
        .transition(.opacity)
    }

    private func open() {
        isRaised = true
        withAnimation(.bouncy(duration: 0.45, extraBounce: 0.05)) { isOpen = true }
    }

    private func close() {
        withAnimation(.smooth(duration: 0.3)) {
            isOpen = false
        } completion: {
            if !isOpen { isRaised = false }
        }
    }

    private func choose(_ option: Option) {
        withAnimation(.smooth(duration: 0.3)) {
            selection = option == selection ? nil : option
            isOpen = false
        } completion: {
            if !isOpen { isRaised = false }
        }
    }
}

/// One option in the open list: title, plus a check when it's the selection.
private struct ChipPickerRow: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void

    public var body: some View {
        Button(action: onTap) {
            HStack {
                Text(title)
                    .font(isSelected ? FTFonts.subheadlineSemibold : FTFonts.subheadline)
                    .foregroundStyle(FTColors.textPrimary)
                Spacer(minLength: 8)
                if isSelected {
                    FTIcons.check
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 12)
                        .foregroundStyle(FTColors.greenAccent)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 36)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
private struct ChipPickerPreviewHost: View {
    @State private var primary: String? = "Chest"
    @State private var secondary: String?
    @State private var mode: String? = "Default"

    private let modes = ["Default", "AMRAP", "Superset"]
    private let muscles = ["Back", "Chest", "Shoulders", "Legs", "Abs", "Triceps", "Biceps", "Full Body"]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                ChipPicker(
                    placeholder: "Primary Muscle",
                    options: muscles,
                    selection: $primary,
                    title: { $0 },
                )
                ChipPicker(
                    placeholder: "Secondary Muscle",
                    options: muscles,
                    selection: $secondary,
                    title: { $0 },
                )
            }
            .zIndex(2)

            // In a chip row: chip height and fill, with an icon and the
            // green accent on the choices that switch a mode on.
            HStack(spacing: 8) {
                ChipPicker(
                    placeholder: "Add as",
                    options: modes,
                    selection: $mode,
                    title: { $0 },
                    style: .chip,
                    icon: { $0 == "AMRAP" ? FTIcons.timer : nil },
                    isAccented: { $0 != "Default" },
                    openHeight: 157,
                )
                Chip(title: "All", isSelected: true) {}
                Chip(title: "Chest", isSelected: false) {}
            }
            .zIndex(1)

            RoundedRectangle(cornerRadius: 16)
                .fill(FTColors.secondary)
                .frame(height: 200)
                .overlay {
                    Text("Content below the chips")
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(FTColors.surface)
    }
}

#Preview("Dark") {
    ChipPickerPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ChipPickerPreviewHost()
        .preferredColorScheme(.light)
}
#endif
