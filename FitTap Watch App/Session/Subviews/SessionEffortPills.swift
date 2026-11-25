import DesignFonts
import SwiftUI

/// "How did it feel?" as three pills: Easy, Medium, Hard. One can be picked;
/// tapping it again clears it.
struct SessionEffortPills: View {
    @Binding var selection: WatchEffort?

    var body: some View {
        HStack(spacing: 4) {
            ForEach(WatchEffort.allCases) { effort in
                let isPicked = selection == effort
                Button {
                    selection = isPicked ? nil : effort
                } label: {
                    Text(effort.title)
                        .font(FTFonts.footnoteSemibold)
                        .foregroundStyle(isPicked ? WatchColors.textOnAccent : effort.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background(Capsule().fill(isPicked ? effort.color : WatchColors.surface))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .animation(.smooth(duration: 0.2), value: selection)
    }
}

#if DEBUG
private struct SessionEffortPillsPreviewHost: View {
    @State private var selection: WatchEffort?

    var body: some View {
        SessionEffortPills(selection: $selection)
    }
}

#Preview("Dark") {
    SessionEffortPillsPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionEffortPillsPreviewHost()
        .preferredColorScheme(.light)
}
#endif
