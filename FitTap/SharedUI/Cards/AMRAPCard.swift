import DesignSystem
import SwiftUI

/// An AMRAP block in a workout's exercise list: how long it runs, and the
/// moves of one round with their reps and load.
///
/// Editing, the time and every value is a pill that opens its picker, each
/// move has a ✕, and "+ Add move" sits under the round. Reading, the same
/// layout drops the pills and buttons and takes no touches.
struct AMRAPCard: View {
    enum Mode {
        /// Read-only: plain values, no buttons.
        case view
        /// Pills, a ✕ per move and "+ Add move".
        case edit
    }

    let item: AMRAPCardItem
    var mode: Mode = .edit
    /// "+ Add move" under the round while editing. Off where moves can't be
    /// picked, as in a workout being done.
    var showsAddMove = true
    var onTapMinutes: () -> Void = {}
    /// Move id of the reps / weight pill tapped.
    var onTapReps: (UUID) -> Void = { _ in }
    var onTapWeight: (UUID) -> Void = { _ in }
    /// Move id of the ✕ tapped.
    var onRemoveMove: (UUID) -> Void = { _ in }
    var onTapAddMove: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            header

            Rectangle()
                .fill(FTColors.divider)
                .frame(height: 1)

            VStack(spacing: 10) {
                ForEach(item.moves) { move in
                    moveRow(move)
                }
                if isEditing, showsAddMove {
                    PillButton(title: "+ Add move", style: .add, size: .compact, action: onTapAddMove)
                        .transition(.opacity)
                }
            }
            .padding(14)
            .animation(.smooth(duration: 0.3), value: item.moves.map(\.id))
        }
        .elevatedSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        // Reading, the card takes no touches: a press on it would start a
        // list's drag-to-reorder lift.
        .allowsHitTesting(isEditing)
    }

    private var isEditing: Bool { mode == .edit }

    /// Taller rows while there are pills to hit.
    private var rowHeight: CGFloat { isEditing ? 44 : 28 }

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("AMRAP")
                    .font(FTFonts.title3Semibold)
                    .foregroundStyle(FTColors.textPrimary)
                Text("As many rounds as possible")
                    .font(FTFonts.footnote)
                    .foregroundStyle(FTColors.textSecondary)
            }
            Spacer(minLength: 0)
            AMRAPValuePill(showsFill: isEditing, action: onTapMinutes) {
                HStack(spacing: 6) {
                    FTIcons.timer
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(FTColors.textSecondary)
                    Text(item.time)
                        .font(FTFonts.bodySemibold)
                        .foregroundStyle(FTColors.textPrimary)
                }
                .padding(.horizontal, isEditing ? 14 : 0)
            }
            .frame(height: 40)
            .fixedSize()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func moveRow(_ move: AMRAPCardItem.Move) -> some View {
        HStack(spacing: 8) {
            Text(move.name)
                .font(FTFonts.headline)
                .foregroundStyle(FTColors.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity, alignment: .leading)

            AMRAPValuePill(showsFill: isEditing, action: { onTapReps(move.id) }) {
                valueLabel(move.reps, unit: "reps")
            }
            .frame(width: isEditing ? Self.repsWidth : nil, height: rowHeight)
            // Reading, a value is only as wide as its text.
            .fixedSize(horizontal: !isEditing, vertical: false)

            AMRAPValuePill(showsFill: isEditing, action: { onTapWeight(move.id) }) {
                valueLabel(move.weight, unit: move.weightUnit)
            }
            .frame(width: isEditing ? Self.weightWidth : nil, height: rowHeight)
            .fixedSize(horizontal: !isEditing, vertical: false)

            if isEditing {
                removeButton { onRemoveMove(move.id) }
                    .transition(.scale(scale: 0.5).combined(with: .opacity))
            }
        }
        .padding(.leading, 2)
    }

    /// Fixed pill widths, so the columns line up down the round.
    private static let repsWidth: CGFloat = 78
    private static let weightWidth: CGFloat = 84

    private func valueLabel(_ value: String, unit: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(value)
                .font(FTFonts.bodySemibold)
                .foregroundStyle(FTColors.textPrimary)
            if let unit {
                Text(unit)
                    .font(FTFonts.footnote)
                    .foregroundStyle(FTColors.textSecondary)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.horizontal, isEditing ? 6 : 0)
    }

    private func removeButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            FTIcons.xMark
                .resizable()
                .scaledToFit()
                .frame(width: 10, height: 10)
                .foregroundStyle(FTColors.textSecondary)
                .frame(width: 30, height: 30)
                .background(Circle().fill(FTColors.secondary))
                .contentShape(Circle())
        }
        .buttonStyle(.press)
        .accessibilityLabel("Remove move")
    }
}

/// A tappable value on the card: a capsule while editing, plain text while
/// reading.
private struct AMRAPValuePill<Label: View>: View {
    let showsFill: Bool
    let action: () -> Void
    @ViewBuilder let label: Label

    var body: some View {
        Button(action: action) {
            label
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Capsule().fill(FTColors.secondary).opacity(showsFill ? 1 : 0))
                .contentShape(Capsule())
        }
        .buttonStyle(.press)
        .allowsHitTesting(showsFill)
    }
}

#if DEBUG
private struct AMRAPCardPreviewHost: View {
    @State private var item = AMRAPCardItem.sample
    @State private var isEditing = true
    @State private var tapped = "Nothing yet"

    var body: some View {
        VStack(spacing: 16) {
            Toggle("Editing", isOn: $isEditing.animation(.smooth(duration: 0.3)))
                .font(FTFonts.body)
                .foregroundStyle(FTColors.textPrimary)
            AMRAPCard(
                item: item,
                mode: isEditing ? .edit : .view,
                onTapMinutes: { tapped = "minutes" },
                onTapReps: { _ in tapped = "reps" },
                onTapWeight: { _ in tapped = "weight" },
                onRemoveMove: { id in
                    item = AMRAPCardItem(time: item.time, moves: item.moves.filter { $0.id != id })
                },
                onTapAddMove: { tapped = "add move" },
            )
            Text(tapped)
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
            Spacer()
        }
        .padding(16)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    AMRAPCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AMRAPCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
