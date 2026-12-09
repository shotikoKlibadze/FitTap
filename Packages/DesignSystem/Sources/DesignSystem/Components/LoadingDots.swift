import SwiftUI

/// A row of five large dots that light up one after another, left to
/// right, over and over: "something is on its way, nothing to read yet".
///
/// It is meant to stand alone in the middle of an otherwise empty screen
/// while the app waits for an answer it can't show any part of. The dots
/// are AI gold, since so far the only thing the app waits this long for is
/// the coach. With Reduce Motion on they stay still, evenly lit.
public struct LoadingDots: View {
    public init() {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPulsing = false

    private let count = 5
    private let dotSize: CGFloat = 14
    /// How long one dot takes to light up or dim.
    private let beat = 0.5

    public var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(FTColors.aiGold)
                    .frame(width: dotSize, height: dotSize)
                    .opacity(reduceMotion || isPulsing ? 1 : 0.2)
                    .scaleEffect(reduceMotion || isPulsing ? 1 : 0.7)
                    // Each dot starts a little after the one before it, so
                    // the light runs along the row.
                    .animation(
                        reduceMotion
                            ? nil
                            : .easeInOut(duration: beat).repeatForever(autoreverses: true).delay(Double(index) * beat / 3),
                        value: isPulsing,
                    )
            }
        }
        .onAppear { isPulsing = true }
        .accessibilityElement()
        .accessibilityLabel("Loading")
    }
}

#if DEBUG
private struct LoadingDotsPreviewHost: View {
    var body: some View {
        LoadingDots()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    LoadingDotsPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    LoadingDotsPreviewHost()
        .preferredColorScheme(.light)
}
#endif
