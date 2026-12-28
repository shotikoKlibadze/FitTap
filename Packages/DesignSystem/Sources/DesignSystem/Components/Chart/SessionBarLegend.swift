import SwiftUI

/// The key to `SessionBarChart`: "■ Clean" and "□ Failed a set", each
/// swatch drawn like its bar. The caller places it, under the chart on
/// the exercise's progress card, so the chart itself stays only bars.
public struct SessionBarLegend: View {
    public init() {}

    public var body: some View {
        HStack(spacing: 14) {
            SessionBarLegendItem(kind: .clean, title: "Clean")
            SessionBarLegendItem(kind: .failed, title: "Failed a set")
        }
        .lineLimit(1)
    }
}

/// One entry of the legend: the bar's swatch and what it means.
private struct SessionBarLegendItem: View {
    let kind: SessionBar.Kind
    let title: String

    var body: some View {
        HStack(spacing: 6) {
            SessionBarSwatch(kind: kind)
            Text(title)
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
        }
    }
}

#if DEBUG
private struct SessionBarLegendPreviewHost: View {
    var body: some View {
        SessionBarLegend()
            .padding(16)
            .elevatedSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    SessionBarLegendPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionBarLegendPreviewHost()
        .preferredColorScheme(.light)
}
#endif
