import DesignSystem
import SwiftUI

/// The top of an exercise's progress: its personal best on a card with a
/// faint green wash — "Personal best · per side" and the day on top, the
/// number large with the rest of the set beside it. When there are enough
/// sessions to analyse, a Coach row closes the card under a hairline; it
/// opens the coach's brief.
struct PersonalBestCard: View {
    let item: PersonalBestItem
    /// Whether the Coach row shows.
    let showsCoach: Bool
    /// Whether the AI can answer; false crosses out its mark.
    let isCoachAvailable: Bool
    let onTapCoach: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        VStack(spacing: 0) {
            PersonalBestCardBest(item: item)
            if showsCoach {
                Rectangle()
                    .fill(FTColors.divider)
                    .frame(height: 1)
                PersonalBestCardCoachRow(isAvailable: isCoachAvailable, action: onTapCoach)
            }
        }
        .background {
            // No `FTColors` token is a tint wash, so it is `greenAccent` at
            // low opacity, as `redAccentSurface` is for red.
            LinearGradient(
                colors: [FTColors.greenAccent.opacity(0.18), FTColors.greenAccent.opacity(0)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing,
            )
        }
        // Clip the wash and the Coach row's press highlight to the corners;
        // the surface and its shadow sit under the clip.
        .clipShape(shape)
        .elevatedSurface(in: shape)
    }
}

/// The best itself: the label and day on one line, the number under them.
private struct PersonalBestCardBest: View {
    let item: PersonalBestItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                Spacer(minLength: 8)
                Text(item.date)
            }
            .font(FTFonts.subheadline)
            .foregroundStyle(FTColors.textSecondary)
            .lineLimit(1)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(item.number)
                    .font(FTFonts.largeTitleBold)
                    .foregroundStyle(FTColors.textPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(item.detail)
                    .font(FTFonts.title3)
                    .foregroundStyle(FTColors.textSecondary)
                    .monospacedDigit()
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 18)
    }

    private var label: String {
        guard let qualifier = item.qualifier else { return "Personal best" }
        return "Personal best · \(qualifier)"
    }
}

/// The card's footer: the gold Apple Intelligence mark, "Coach", and
/// "Analyze" with a chevron on the right.
private struct PersonalBestCardCoachRow: View {
    let isAvailable: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                (isAvailable ? FTIcons.appleIntelligence : FTIcons.appleIntelligenceUnavailable)
                    .font(FTFonts.subheadline)
                    .foregroundStyle(FTColors.aiGold)
                    .contentTransition(.symbolEffect(.replace))
                Text("Coach")
                    .font(FTFonts.bodySemibold)
                    .foregroundStyle(FTColors.textPrimary)
                Spacer(minLength: 8)
                Text("Analyze")
                    .font(FTFonts.subheadline)
                    .foregroundStyle(FTColors.textSecondary)
                FTIcons.chevronRight
                    .font(FTFonts.footnoteSemibold)
                    .foregroundStyle(FTColors.textSecondary)
            }
            .padding(.horizontal, 18)
            .frame(height: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.press)
        .accessibilityLabel(isAvailable ? "Coach, analyze" : "Coach, analyze, AI not available")
    }
}

#if DEBUG
private struct PersonalBestCardPreviewHost: View {
    /// Tap Coach to cross out its mark; tap again to bring it back.
    @State private var isCoachAvailable = true

    var body: some View {
        VStack(spacing: 16) {
            PersonalBestCard(item: .sample, showsCoach: true, isCoachAvailable: isCoachAvailable) {
                isCoachAvailable.toggle()
            }
            PersonalBestCard(
                item: PersonalBestItem(number: "BW + 10", detail: "kg × 6", qualifier: nil, date: "Nov 18"),
                showsCoach: false,
                isCoachAvailable: true,
                onTapCoach: {},
            )
        }
        .padding(16)
        .frame(maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    PersonalBestCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    PersonalBestCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
