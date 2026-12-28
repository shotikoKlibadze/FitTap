import DesignSystem
import SwiftUI

/// One session of an exercise as its own small card. On the left a rail,
/// the day, and how it went under it: a session with a failed set says
/// "Failed a set" in red on a dotted red rail; otherwise how it felt —
/// Easy, Medium or Hard in its colour, on a rail of that colour — or "Not
/// rated" in grey on a grey rail. On the right the top set's weight, and
/// each set's reps under it, a failed set's in red.
struct SessionCard: View {
    let item: ExerciseSessionItem

    private let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)

    var body: some View {
        HStack(spacing: 12) {
            SessionCardRail(color: railColor, isDotted: item.failed)
                .frame(width: 3, height: 34)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(FTFonts.body)
                    .foregroundStyle(FTColors.textPrimary)
                SessionCardStatus(item: item)
            }
            .lineLimit(1)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(item.value)
                        .font(FTFonts.bodySemibold)
                        .foregroundStyle(FTColors.textPrimary)
                    if let suffix = item.valueSuffix {
                        Text(suffix)
                            .font(FTFonts.body)
                            .foregroundStyle(FTColors.textSecondary)
                    }
                }
                setsLine
                    .font(FTFonts.footnote)
            }
            .monospacedDigit()
            .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(minHeight: 62)
        .elevatedSurface(in: shape, elevation: .compact)
        .accessibilityElement(children: .combine)
    }

    /// "8 · 8 · 8 · 6", a failed set's reps in red.
    private var setsLine: Text {
        item.sets.enumerated().reduce(Text("")) { line, entry in
            let (index, set) = entry
            let separator = Text(index == 0 ? "" : " · ").foregroundStyle(FTColors.textSecondary)
            let reps = Text(set.text).foregroundStyle(set.failed ? FTColors.redAccent : FTColors.textSecondary)
            return Text("\(line)\(separator)\(reps)")
        }
    }

    private var railColor: Color {
        if item.failed { return FTColors.redAccent }
        return item.effort?.color ?? FTColors.separator
    }
}

/// How the session went, under its day: "Failed a set", the rating, or
/// "Not rated". Failing and a rating never show together.
private struct SessionCardStatus: View {
    let item: ExerciseSessionItem

    var body: some View {
        if item.failed {
            HStack(spacing: 5) {
                Circle()
                    .strokeBorder(FTColors.redAccent, lineWidth: 1.5)
                    .frame(width: 9, height: 9)
                Text("Failed a set")
                    .font(FTFonts.footnoteSemibold)
                    .foregroundStyle(FTColors.redAccent)
            }
        } else if let effort = item.effort {
            Text(effort.title)
                .font(FTFonts.footnoteSemibold)
                .foregroundStyle(effort.color)
        } else {
            Text("Not rated")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
        }
    }
}

/// The thin line on the left: solid, or dotted for a failed session.
private struct SessionCardRail: View {
    let color: Color
    let isDotted: Bool

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                path.move(to: CGPoint(x: proxy.size.width / 2, y: proxy.size.width / 2))
                path.addLine(to: CGPoint(x: proxy.size.width / 2, y: proxy.size.height - proxy.size.width / 2))
            }
            .stroke(
                color,
                style: StrokeStyle(lineWidth: proxy.size.width, lineCap: .round, dash: isDotted ? [0.1, 6] : []),
            )
        }
    }
}

#if DEBUG
private struct SessionCardPreviewHost: View {
    var body: some View {
        VStack(spacing: 8) {
            ForEach(ExerciseSessionItem.samples) { item in
                SessionCard(item: item)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    SessionCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
