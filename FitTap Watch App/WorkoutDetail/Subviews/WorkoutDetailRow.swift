import DesignFonts
import SwiftUI

/// One exercise of a workout: its name, and what's planned for it on the
/// line below — "Bench Press", "3 × 10 · 20 kg".
struct WorkoutDetailRow: View {
    let name: String
    let detail: String

    var body: some View {
        // Always two lines, so every row is the same height whatever the
        // lengths; a long line shrinks a little before it is ever cut.
        VStack(alignment: .leading, spacing: 1) {
            Text(name)
                .font(FTFonts.headlineBold)
                .foregroundStyle(WatchColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(detail)
                .font(FTFonts.footnote)
                .foregroundStyle(WatchColors.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(WatchColors.surface))
    }
}

#if DEBUG
private struct WorkoutDetailRowPreviewHost: View {
    var body: some View {
        VStack(spacing: 6) {
            WorkoutDetailRow(name: "Pull-Up", detail: "2 × 8 · BW")
            WorkoutDetailRow(name: "Incline Dumbbell Press", detail: "10, 8, 8, 6 · 17.5 kg /side")
        }
    }
}

#Preview("Dark") {
    WorkoutDetailRowPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutDetailRowPreviewHost()
        .preferredColorScheme(.light)
}
#endif
