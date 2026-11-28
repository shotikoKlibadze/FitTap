import DesignSystem
import SwiftUI

/// One workout in History: a bar in the workout's colour, the name (with a
/// "New best" tag when an exercise beat its best), the day and what was
/// done, and how long it took. A missed one has a dashed red bar, "Missed"
/// in red and no length. Tapping opens the workout.
struct HistoryWorkoutRow: View {
    let item: HistoryWorkoutItem
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                HistoryColorBar(color: item.color, isMissed: item.isMissed)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(item.name)
                            .font(FTFonts.headline)
                            .foregroundStyle(FTColors.textPrimary)
                            .lineLimit(1)
                        if item.isNewBest {
                            NewBestTag()
                        }
                    }
                    detail
                }
                Spacer(minLength: 8)
                if let duration = item.duration {
                    Text(duration)
                        .font(FTFonts.headlineBold)
                        .foregroundStyle(FTColors.textPrimary)
                        .monospacedDigit()
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 64)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .clipShape(shape)
        .elevatedSurface(in: shape)
    }

    private var detail: some View {
        Group {
            if item.isMissed {
                Text("\(item.detail) · \(Text("Missed").foregroundStyle(FTColors.redAccent))")
            } else {
                Text(item.detail)
            }
        }
        .font(FTFonts.footnote)
        .foregroundStyle(FTColors.textSecondary)
        .monospacedDigit()
        .lineLimit(1)
    }
}

/// The bar at a row's leading edge: solid in the workout's colour, or
/// dashed red when the workout was missed.
private struct HistoryColorBar: View {
    let color: Color
    let isMissed: Bool

    private let width: CGFloat = 4
    private let height: CGFloat = 36

    var body: some View {
        if isMissed {
            VStack(spacing: 3) {
                ForEach(0..<6, id: \.self) { _ in
                    Capsule()
                        .fill(FTColors.redAccent)
                }
            }
            .frame(width: width, height: height)
        } else {
            Capsule()
                .fill(color)
                .frame(width: width, height: height)
        }
    }
}

#if DEBUG
private struct HistoryWorkoutRowPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 10) {
            ForEach(HistoryWorkoutItem.samples) { item in
                HistoryWorkoutRow(item: item) { taps += 1 }
            }
            Text("\(taps) taps")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    HistoryWorkoutRowPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    HistoryWorkoutRowPreviewHost()
        .preferredColorScheme(.light)
}
#endif
