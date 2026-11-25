import DesignFonts
import SwiftUI

/// One of the user's workouts in the picker: its dot and name, what's in it
/// underneath, and a chevron. The whole row is the tap target.
struct ChooseWorkoutRow: View {
    let title: String
    let dotColor: Color
    let summary: String
    let action: () -> Void

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                // A ring, as on a planned day: picking it plans it.
                WorkoutDot(status: .planned, color: dotColor)
                    .frame(width: 9, height: 9)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(FTFonts.headlineBold)
                        .foregroundStyle(WatchColors.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(summary)
                        .font(FTFonts.footnote)
                        .foregroundStyle(WatchColors.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(FTFonts.footnoteSemibold)
                    .foregroundStyle(WatchColors.textSecondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(WatchColors.surface))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
private struct ChooseWorkoutRowPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        ChooseWorkoutRow(
            title: taps == 0 ? "Push Day" : "Tapped \(taps)",
            dotColor: .pink,
            summary: "3 exercises · 7 sets",
        ) { taps += 1 }
    }
}

#Preview("Dark") {
    ChooseWorkoutRowPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ChooseWorkoutRowPreviewHost()
        .preferredColorScheme(.light)
}
#endif
