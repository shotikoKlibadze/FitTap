import SwiftUI

/// The app's navigation bar: inline title plus an optional glass button on
/// each side — a glyph or a short word. A nil slot shows nothing. Screens
/// never draw their own header rows — they attach this with `.appToolbar(...)`.
struct AppToolbarModifier: ViewModifier {
    let title: String?
    let leading: AppToolbarButton?
    let trailing: AppToolbarButton?

    /// A dimmed overlay inside is up (`hidesEdgeFades`): the fade steps aside
    /// so it doesn't sit undimmed on top of the dim as a band.
    @State private var fadeHidden = false

    func body(content: Content) -> some View {
        content
            // Every toolbar screen starts its content 8pt below the bar.
            .safeAreaPadding(.top, 8)
            .onPreferenceChange(EdgeFadesHiddenKey.self) { hidden in
                MainActor.assumeIsolated {
                    withAnimation(.smooth(duration: 0.3)) { fadeHidden = hidden }
                }
            }
            // Fade behind the status bar + bar row: content dissolves as it
            // scrolls under. Sized to the top safe area (read from the content
            // view, which starts at the bar's bottom) and lifted above it, so
            // it never covers content at rest.
            .overlay(alignment: .top) {
                GeometryReader { proxy in
                    FTGradients.fadeTop
                        .frame(height: proxy.safeAreaInsets.top)
                        .offset(y: -proxy.safeAreaInsets.top)
                }
                .opacity(fadeHidden ? 0 : 1)
                .allowsHitTesting(false)
            }
            .navigationBarBackButtonHidden()
            // Hiding the system back button also switches UIKit's edge-swipe
            // off; put it back.
            .restoresInteractivePop()
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            // Kill the scroll-under blur the system draws at the top edge.
            .scrollEdgeEffectHidden(true, for: .top)
            // Pushed screens cover the tab bar; it returns on pop to the tab root.
            .toolbarVisibility(.hidden, for: .tabBar)
            // The buttons are plain glyphs on the system's shared glass, never
            // glass of our own: UIKit morphs its own bar-item glass from one
            // screen to the next on push and pop, but fades custom chrome out
            // and back in.
            .toolbar {
                if let leading {
                    ToolbarItem(placement: .topBarLeading) {
                        AppToolbarIconButton(button: leading)
                    }
                }

                if let title {
                    ToolbarItem(placement: .principal) {
                        Text(title)
                            .font(FTFonts.headline)
                            .foregroundStyle(FTColors.textPrimary)
                            .lineLimit(1)
                    }
                }

                if let trailing {
                    ToolbarItem(placement: .topBarTrailing) {
                        AppToolbarIconButton(button: trailing)
                    }
                }
            }
    }
}

/// A bar item's glyph or word. The system draws the glass capsule around it.
private struct AppToolbarIconButton: View {
    let button: AppToolbarButton

    /// Fits "Cancel" in the body font; anything shorter is padded to it.
    private let textMinWidth: CGFloat = 56

    public var body: some View {
        Button(action: button.action) {
            switch button.label {
            case .icon(let icon):
                icon.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(button.tint ?? FTColors.textPrimary)
                    .frame(width: 35, height: 35)
                    .contentShape(Rectangle())
            case .text(let title):
                Text(title)
                    .font(FTFonts.body)
                    .foregroundStyle(FTColors.textPrimary)
                    .lineLimit(1)
                    // The bar is UIKit-hosted, so the screen's animation never
                    // reaches it: crossfade a changed word here instead.
                    .contentTransition(.opacity)
                    .animation(.smooth(duration: 0.3), value: title)
                    // Short words share one width, so swapping "Edit" for
                    // "Cancel" doesn't resize the glass around them.
                    .frame(minWidth: textMinWidth)
                    .padding(.horizontal, 8)
                    .frame(height: 35)
                    .contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
    }
}

public extension View {
    /// Attaches `AppToolbar`. `title: nil` leaves the principal slot empty;
    /// a nil `leading`/`trailing` shows nothing on that side.
    func appToolbar(
        title: String?,
        leading: AppToolbarButton? = nil,
        trailing: AppToolbarButton? = nil,
    ) -> some View {
        modifier(AppToolbarModifier(title: title, leading: leading, trailing: trailing))
    }
}

#if DEBUG
private struct AppToolbarPreviewHost: View {
    @State private var tapped = "—"
    @State private var showsTextButton = false
    /// Tapping the text button flips it between "Edit" and "Cancel", to see
    /// the word crossfade inside a glass that keeps its size.
    @State private var isEditing = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Tapped: \(tapped)")
                    .font(FTFonts.body)
                    .foregroundStyle(FTColors.textSecondary)
                Toggle("Text button", isOn: $showsTextButton)
                    .font(FTFonts.body)
                    .foregroundStyle(FTColors.textPrimary)
                    .padding(.horizontal, 40)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FTColors.background)
            .appToolbar(
                title: "Add Exercise",
                leading: AppToolbarButton(.back) { tapped = "back" },
                trailing: showsTextButton
                    ? AppToolbarButton(title: isEditing ? "Cancel" : "Edit") {
                        isEditing.toggle()
                        tapped = isEditing ? "edit" : "cancel"
                    }
                    : AppToolbarButton(.confirm) { tapped = "confirm" },
            )
        }
    }
}
#Preview("Dark") {
    AppToolbarPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AppToolbarPreviewHost()
        .preferredColorScheme(.light)
}
#endif
