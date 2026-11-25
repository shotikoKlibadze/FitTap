import SwiftUI

/// Page indicator where the current page is a short bar and its neighbours
/// are dots: three on each side, fading with distance. The bar always sits
/// in the centre. Moving to another page slides the row one step, and the
/// dot arriving in the centre stretches into the bar while the old bar
/// shrinks back to a dot.
///
/// It shows a window, not every page, so it works for a few pages or for
/// hundreds (the weeks on Home). `PageDots` is the round-dot sibling that
/// can also follow a finger; this one moves only between whole pages.
public struct StretchPageDots: View {
    let count: Int
    let current: Int

    public init(count: Int, current: Int) {
        self.count = count
        self.current = current
    }

    private let dotSize: CGFloat = 6
    private let barWidth: CGFloat = 18
    /// Edge to edge between neighbours.
    private let gap: CGFloat = 5
    /// Dots shown on each side of the bar.
    private let reach = 3

    public var body: some View {
        ZStack {
            ForEach(pages, id: \.self) { page in
                let distance = page - current
                Capsule()
                    .fill(distance == 0 ? FTColors.textPrimary : FTColors.textSecondary)
                    .frame(width: distance == 0 ? barWidth : dotSize, height: dotSize)
                    .opacity(opacity(abs(distance)))
                    .offset(x: offset(distance))
            }
        }
        .frame(width: barWidth + CGFloat(reach * 2) * (dotSize + gap), height: dotSize)
        .animation(.smooth(duration: 0.3), value: current)
        .accessibilityElement()
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }

    /// The pages in the window, plus one unseen page past each end, so a
    /// dot is already in place when it slides into view.
    private var pages: [Int] {
        guard count > 0 else { return [] }
        let low = max(0, current - reach - 1)
        let high = min(count - 1, current + reach + 1)
        return low <= high ? Array(low...high) : []
    }

    /// Where a page's centre sits, measured from the bar's centre: half the
    /// bar, a gap and half a dot to the first neighbour, then a dot and a
    /// gap for each one after it.
    private func offset(_ distance: Int) -> CGFloat {
        guard distance != 0 else { return 0 }
        let first = barWidth / 2 + gap + dotSize / 2
        let further = CGFloat(abs(distance) - 1) * (dotSize + gap)
        return (distance > 0 ? 1 : -1) * (first + further)
    }

    /// Full on the bar, fainter with each step away, gone past the window.
    private func opacity(_ distance: Int) -> Double {
        switch distance {
        case 0: 1
        case 1: 0.55
        case 2: 0.35
        case 3: 0.18
        default: 0
        }
    }
}

#if DEBUG
private struct StretchPageDotsPreviewHost: View {
    @State private var current = 3
    private let count = 30

    var body: some View {
        VStack(spacing: 24) {
            StretchPageDots(count: count, current: current)
            // Three pages only: the row ends where the pages do.
            StretchPageDots(count: 3, current: current % 3)
            HStack {
                Button("Previous") { current = max(0, current - 1) }
                Button("Next") { current = min(count - 1, current + 1) }
            }
            .font(FTFonts.body)
            .foregroundStyle(FTColors.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    StretchPageDotsPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    StretchPageDotsPreviewHost()
        .preferredColorScheme(.light)
}
#endif
