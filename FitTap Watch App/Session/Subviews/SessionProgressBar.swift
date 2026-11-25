import SwiftUI

/// The workout as one row of short bars, one per exercise in order: the
/// workout's colour once every set is checked, red if one of them failed,
/// bright for the exercise in view, a faint white for the rest. One look says how far along the
/// workout is and where you are in it.
struct SessionProgressBar: View {
    enum Segment {
        /// Not finished, and not the one in view.
        case open
        /// The exercise in view, not finished yet.
        case current
        /// Every set checked, none failed.
        case done
        /// Every set checked, at least one failed.
        case failed
    }

    /// One per exercise, first exercise first.
    let segments: [Segment]
    /// The workout's colour, for the finished bars.
    let color: Color

    var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(segments.enumerated()), id: \.offset) { _, segment in
                Capsule()
                    .fill(color(for: segment))
                    .frame(maxWidth: .infinity)
                    .frame(height: 4)
            }
        }
        .animation(.smooth(duration: 0.25), value: segments)
    }

    private func color(for segment: Segment) -> Color {
        switch segment {
        case .open: WatchColors.railTrack
        case .current: WatchColors.textPrimary
        case .done: color
        case .failed: WatchColors.redAccent
        }
    }
}

#if DEBUG
private struct SessionProgressBarPreviewHost: View {
    @State private var page = 0

    var body: some View {
        // Tap to finish the exercise in view and move on; the third fails.
        SessionProgressBar(segments: (0..<5).map { index in
            if index < page { return index == 2 ? .failed : .done }
            return index == page ? .current : .open
        }, color: .pink)
        .frame(maxWidth: .infinity, minHeight: 40)
        .contentShape(Rectangle())
        .onTapGesture { page = (page + 1) % 6 }
    }
}

#Preview("Dark") {
    SessionProgressBarPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionProgressBarPreviewHost()
        .preferredColorScheme(.light)
}
#endif
