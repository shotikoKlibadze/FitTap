import DesignSystem
import SwiftUI

/// A finished workout's exercises in one card, a thin line between rows.
/// Each row: the name, a "New best" tag when it set one, and its sets on
/// one line under it ("10×20 · 10×20 · 6×22.5") — a failed set red, a set
/// never checked off faded. How it felt sits on the right: a dot and the
/// word in its colour, or "Not done".
struct WorkoutExerciseList: View {
    let items: [WorkoutExerciseLogItem]

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                if index > 0 {
                    Rectangle()
                        .fill(FTColors.divider)
                        .frame(height: 1)
                        .padding(.leading, 16)
                }
                WorkoutExerciseListRow(item: item)
            }
        }
        .elevatedSurface(in: shape, elevation: .compact)
    }
}

/// One exercise.
private struct WorkoutExerciseListRow: View {
    let item: WorkoutExerciseLogItem

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(item.name)
                        .font(FTFonts.headline)
                        .foregroundStyle(FTColors.textPrimary)
                        .lineLimit(1)
                    if item.isNewBest {
                        NewBestTag()
                    }
                }
                setsLine
                    .font(FTFonts.footnote)
                    .monospacedDigit()
                    .lineLimit(2)
            }
            Spacer(minLength: 8)
            if let status {
                HStack(spacing: 6) {
                    Circle()
                        .fill(status.color)
                        .frame(width: 7, height: 7)
                    Text(status.title)
                        .font(FTFonts.footnoteSemibold)
                        .foregroundStyle(status.color)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    /// The sets joined by " · ", each in its own colour.
    private var setsLine: Text {
        item.chips.enumerated().reduce(Text("")) { line, entry in
            let (index, chip) = entry
            let separator = Text(index == 0 ? "" : " · ").foregroundStyle(FTColors.textSecondary)
            return Text("\(line)\(separator)\(Text(chip.text).foregroundStyle(color(of: chip)))")
        }
    }

    private func color(of chip: WorkoutSetChip) -> Color {
        switch chip.style {
        case .done: FTColors.textSecondary
        case .failed: FTColors.redAccent
        case .notDone: FTColors.textSecondaryPlaceholder
        }
    }

    /// "Hard" in red, "Not done" in grey, or nothing when it wasn't rated.
    private var status: (title: String, color: Color)? {
        if item.isNotDone { return ("Not done", FTColors.textSecondary) }
        return item.effort.map { ($0.title, $0.color) }
    }
}

#if DEBUG
private struct WorkoutExerciseListPreviewHost: View {
    /// Tap to drop the last exercise, as a shorter workout would.
    @State private var count = WorkoutExerciseLogItem.samples.count

    var body: some View {
        WorkoutExerciseList(items: Array(WorkoutExerciseLogItem.samples.prefix(count)))
            .onTapGesture { count = count > 1 ? count - 1 : WorkoutExerciseLogItem.samples.count }
            .padding(16)
            .frame(maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    WorkoutExerciseListPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutExerciseListPreviewHost()
        .preferredColorScheme(.light)
}
#endif
