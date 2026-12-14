import DesignSystem
import SwiftUI

/// A finished workout: its name with a dot in its colour and when it ran.
/// A strength workout then shows tiles of its duration, sets, volume and
/// new bests, and its exercises in one list with their sets on a line
/// each. A cardio workout shows the run instead: the distance large with
/// time, heart rate, calories and effort, three speed tiles, and a table
/// of the time and speed in each heart-rate zone. Last, the new bests in a
/// list of their own, each with what got better.
struct WorkoutDetailsView: View {
    let name: String
    let color: Color
    /// "Fri, Oct 31 · 18:10 – 19:02".
    let dateLine: String
    let tiles: [WorkoutStatTile]
    let exercises: [WorkoutExerciseLogItem]
    /// A cardio workout's numbers; nil for strength, which shows tiles and
    /// exercises instead.
    let run: RunDetailsItem?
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
                if let run {
                    RunHeroCard(item: run, color: color)
                    if !run.speeds.isEmpty {
                        RunSpeedTiles(speeds: run.speeds)
                    }
                    if !run.zones.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "Zones and speed")
                                .frame(minHeight: 30)
                            ZoneSpeedTable(zones: run.zones)
                        }
                    }
                } else {
                    WorkoutStatGrid(tiles: tiles, color: color)
                }
                if run == nil, !exercises.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .firstTextBaseline) {
                            SectionHeader(title: "Exercises")
                            Spacer(minLength: 8)
                            Text("\(exercises.count)")
                                .font(FTFonts.subheadline)
                                .foregroundStyle(FTColors.textSecondary)
                                .monospacedDigit()
                        }
                        .frame(minHeight: 30)
                        WorkoutExerciseList(items: exercises)
                    }
                }
                if !newBests.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: newBests.count == 1 ? "New best" : "New bests")
                            .frame(minHeight: 30)
                        NewBestList(items: newBests)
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
    /// Tap to switch between a strength workout and a run.
    @State private var isRun = false

    var body: some View {
        WorkoutDetailsView(
            name: isRun ? "Indoor Run" : "Push Day",
            color: .pink,
            dateLine: "Fri, Oct 31 · 18:10 – 19:02",
            tiles: WorkoutStatTile.samples,
            exercises: WorkoutExerciseLogItem.samples,
            run: isRun ? .sample : nil,
            newBests: isRun ? [] : NewBestItem.samples,
        )
        .onTapGesture { isRun.toggle() }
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
