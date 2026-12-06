import DesignSystem
import SwiftUI

/// A finished workout: its name with a dot in its colour, when it ran, the
/// hero card with its time, heart rate, calories and effort, a run's time
/// in each heart-rate zone, and one card for each new best set in it, with
/// the coach's note. The exercises come
/// later, below.
struct WorkoutDetailsView: View {
    let name: String
    let color: Color
    /// "Fri, Oct 31 · 18:10 – 19:02".
    let dateLine: String
    let hero: WorkoutHeroItem
    /// A run's time in each zone; empty hides the section.
    let zoneRows: [HeartRateZoneRow]
    let newBests: [NewBestItem]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 10) {
                        Circle()
                            .fill(color)
                            .frame(width: 10, height: 10)
                        Text(name)
                            .font(FTFonts.largeTitleBold)
                            .foregroundStyle(FTColors.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    Text(dateLine)
                        .font(FTFonts.subheadline)
                        .foregroundStyle(FTColors.textSecondary)
                        .monospacedDigit()
                }
                WorkoutHeroCard(item: hero, color: color)
                if !zoneRows.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Heart Rate Zones")
                            .frame(minHeight: 30)
                        HeartRateZoneList(rows: zoneRows)
                    }
                }
                if !newBests.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: newBests.count == 1 ? "New best" : "New bests")
                            .frame(minHeight: 30)
                        ForEach(newBests) { item in
                            NewBestCard(item: item)
                        }
                    }
                }
            }
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        .background(FTColors.background)
    }
}

#if DEBUG
private struct WorkoutDetailsViewPreviewHost: View {
    @State private var hasWatch = true

    private let zoneRows = [
        HeartRateZoneRow(zone: 1, range: "<137", time: 1226),
        HeartRateZoneRow(zone: 2, range: "138–148", time: 595),
        HeartRateZoneRow(zone: 3, range: "149–159", time: 343),
        HeartRateZoneRow(zone: 4, range: "160–170", time: 590),
        HeartRateZoneRow(zone: 5, range: "171+", time: 63),
    ]

    var body: some View {
        WorkoutDetailsView(
            name: "Push Day",
            color: .pink,
            dateLine: "Fri, Oct 31 · 18:10 – 19:02",
            hero: hasWatch ? .sample : .timeOnly,
            zoneRows: hasWatch ? zoneRows : [],
            newBests: NewBestItem.samples,
        )
        .onTapGesture { hasWatch.toggle() }
    }
}

#Preview("Dark") {
    WorkoutDetailsViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutDetailsViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
