import DesignFonts
import SwiftUI

/// The session's fixed header: the exercise's name on the left, the time
/// since the workout started on the right, and under them the workout's
/// exercises as a row of bars that fills up. The name, the timer and the
/// filled bars are in the workout's own colour. It never moves when the page
/// changes; only the name fades from the old exercise to the new one.
struct SessionHeader: View {
    /// The page in view. A new value fades the name over.
    let pageID: Int
    /// "Bench Press"; "All done?" on the last page.
    let title: String
    /// The workout's colour.
    let color: Color
    let startedAt: Date
    /// One bar per exercise, in order.
    let progress: [SessionProgressBar.Segment]

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                // One on top of the other, so the old name fades out in
                // the very place the new one fades in.
                ZStack(alignment: .leading) {
                    // One size for every exercise: a name too long for the
                    // line is cut with "…", never shrunk.
                    Text(title)
                        .font(FTFonts.headlineBold)
                        .foregroundStyle(color)
                        .lineLimit(1)
                        .id(pageID)
                        .transition(.opacity)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                // Counts up by itself; no timer of ours to keep running.
                Text(timerInterval: startedAt...Date.distantFuture, countsDown: false)
                    .font(FTFonts.footnoteSemibold)
                    .monospacedDigit()
                    .foregroundStyle(color)
                    .multilineTextAlignment(.trailing)
            }
            SessionProgressBar(segments: progress, color: color)
        }
        .padding(.horizontal, 8)
        .animation(.smooth(duration: 0.25), value: pageID)
    }
}

#if DEBUG
private struct SessionHeaderPreviewHost: View {
    @State private var page = 0
    private let names = ["Bench Press", "Cable Fly", "Pull-Up"]

    var body: some View {
        // Tap to finish the exercise in view and move to the next.
        SessionHeader(
            pageID: page,
            title: names[page],
            color: .pink,
            startedAt: .now,
            progress: (0..<3).map { $0 < page ? .done : ($0 == page ? .current : .open) },
        )
        .contentShape(Rectangle())
        .onTapGesture { page = (page + 1) % 3 }
    }
}

#Preview("Dark") {
    SessionHeaderPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionHeaderPreviewHost()
        .preferredColorScheme(.light)
}
#endif
