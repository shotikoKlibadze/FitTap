import SwiftUI

public extension View {
    /// The top fade for a scroll view under a navigation bar's large title:
    /// once the title has shrunk into the bar, the screen background fades
    /// in behind the bar, so content dissolves under it, as under
    /// `AppToolbar` on pushed screens.
    ///
    /// Not before: the fade sits over the bar, and while the large title is
    /// out it would cover part of it. The title shrinks by as much as the
    /// content scrolls, so it has fully shrunk once the content has scrolled
    /// further than the bar's bottom edge moved up. That is read from the
    /// layout, never from fixed bar heights.
    ///
    /// Attach it to the `ScrollView` itself, and hide the system bar's own
    /// background and scroll-edge blur on the Screen:
    ///
    /// ```swift
    /// ScrollView { … }
    ///     .largeTitleFade()
    /// // on the Screen:
    /// .navigationBarTitleDisplayMode(.large)
    /// .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
    /// .scrollEdgeEffectHidden(true, for: .top)
    /// ```
    func largeTitleFade() -> some View {
        modifier(LargeTitleFadeModifier())
    }
}

private struct LargeTitleFadeModifier: ViewModifier {
    /// How far the content has scrolled from rest.
    @State private var scrolled: CGFloat = 0
    /// The bar's bottom edge from the screen top now: it moves up as the
    /// large title shrinks.
    @State private var barBottom: CGFloat = 0
    /// The bar's bottom edge with the large title fully out.
    @State private var restBarBottom: CGFloat = 0

    private var isTitleShrunk: Bool {
        scrolled - (restBarBottom - barBottom) > 1
    }

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top
            } action: { _, offset in
                scrolled = offset
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.safeAreaInsets.top
            } action: { top in
                barBottom = top
                if scrolled <= 0 { restBarBottom = top }
            }
            // Sized to the top safe area and lifted above it, as in `AppToolbar`.
            .overlay(alignment: .top) {
                GeometryReader { proxy in
                    FTGradients.fadeTop
                        .frame(height: proxy.safeAreaInsets.top)
                        .offset(y: -proxy.safeAreaInsets.top)
                }
                .opacity(isTitleShrunk ? 1 : 0)
                .animation(.smooth(duration: 0.2), value: isTitleShrunk)
                .allowsHitTesting(false)
            }
    }
}

#if DEBUG
private struct LargeTitleFadePreviewHost: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(0..<20, id: \.self) { index in
                        Text("Row \(index)")
                            .font(FTFonts.body)
                            .foregroundStyle(FTColors.textPrimary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 64)
                            .elevatedSurface(in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                .padding(.top)
            }
            .contentMargins(.horizontal, 16, for: .scrollContent)
            .scrollIndicators(.hidden)
            .largeTitleFade()
            .background(FTColors.background)
            .navigationTitle("Scroll me")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .scrollEdgeEffectHidden(true, for: .top)
        }
    }
}

#Preview("Dark") {
    LargeTitleFadePreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    LargeTitleFadePreviewHost()
        .preferredColorScheme(.light)
}
#endif
