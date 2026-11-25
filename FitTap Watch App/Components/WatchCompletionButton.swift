import DesignFonts
import SwiftUI

/// A round check to mark a set done, the iPhone's `CompletionButton` for the
/// Watch. Open, it's a quiet gray ring around a gray check; done, both turn
/// green; failed, a red ring around a red ✕.
///
/// A tap flips between open and done (and takes a failed one back to open).
/// Holding it opens a second choice: the circle grows into a short capsule
/// with a red ✕ where the button was and a green ✓ beside it, so a set can
/// be marked failed — attempted, not completed. Picking one collapses it;
/// left alone, it collapses on its own after a few seconds with nothing
/// changed.
///
/// On the phone the capsule grows upward. Here it grows sideways, into the
/// row: the first set sits right under the screen's header, where a capsule
/// growing upward would be cut off.
///
/// The button never owns its status: it reports the status the user chose
/// through `onChange`, and the owner writes it back.
struct WatchCompletionButton: View {
    enum Status {
        case open
        case done
        case failed
    }

    let status: Status
    let onChange: (Status) -> Void

    static let diameter: CGFloat = 30

    /// The gap around and between the choices in the open capsule.
    private let capsulePadding: CGFloat = 3
    /// How long the capsule waits for a pick before closing by itself.
    private let autoCloseDelay: Duration = .seconds(3)
    /// How long a press must last to open the choices.
    private let holdDuration: Double = 0.35

    @State private var isExpanded = false
    @State private var isPressing = false
    /// Opens the choices once the press has lasted `holdDuration`.
    @State private var holdTimer: Task<Void, Never>?

    var body: some View {
        // The slot in the layout is always the collapsed circle; the capsule
        // floats over the row, growing from the same trailing edge.
        Color.clear
            .frame(width: Self.diameter, height: Self.diameter)
            .overlay(alignment: .trailing) {
                if isExpanded {
                    choices
                        // Its ✕ sits exactly where the button was.
                        .offset(x: capsulePadding)
                        .transition(.scale(scale: 0.5, anchor: .trailing).combined(with: .opacity))
                } else {
                    mark
                        .transition(.scale(scale: 0.5, anchor: .trailing).combined(with: .opacity))
                }
            }
            .animation(.smooth(duration: 0.25), value: isExpanded)
            .animation(.smooth(duration: 0.2), value: status)
            .onChange(of: status) { isExpanded = false }
            .task(id: isExpanded) {
                guard isExpanded else { return }
                try? await Task.sleep(for: autoCloseDelay)
                isExpanded = false
            }
            .sensoryFeedback(.success, trigger: status) { _, new in new == .done }
            .sensoryFeedback(.warning, trigger: status) { _, new in new == .failed }
            .sensoryFeedback(.impact(weight: .light), trigger: isExpanded) { _, new in new }
    }

    private var mark: some View {
        glyph(for: status)
            .frame(width: Self.diameter, height: Self.diameter)
            .overlay {
                Circle()
                    .strokeBorder(ringColor, lineWidth: 2)
            }
            .contentShape(Circle())
            .scaleEffect(isPressing ? 0.9 : 1)
            .animation(.smooth(duration: 0.15), value: isPressing)
            .onTapGesture { onChange(status == .open ? .done : .open) }
            .onLongPressGesture(minimumDuration: holdDuration) {
                isExpanded = true
            } onPressingChanged: { pressing in
                isPressing = pressing
                holdTimer?.cancel()
                guard pressing else { return }
                // Inside a scroll view the long press only reports on lift;
                // the press itself starts on touch, so the choices open from
                // this timer while the finger is still down. Letting go or
                // scrolling ends the press and cancels it.
                holdTimer = Task {
                    try? await Task.sleep(for: .seconds(holdDuration))
                    guard !Task.isCancelled else { return }
                    isExpanded = true
                }
            }
    }

    private var choices: some View {
        HStack(spacing: capsulePadding) {
            choice(.done)
            choice(.failed)
        }
        .padding(capsulePadding)
        // Solid, so the set's words don't show through from underneath.
        .background(Capsule().fill(WatchColors.surface))
        .overlay(Capsule().strokeBorder(WatchColors.separator, lineWidth: 1))
    }

    private func choice(_ picked: Status) -> some View {
        Button {
            isExpanded = false
            onChange(picked)
        } label: {
            glyph(for: picked, onFill: true)
                .frame(width: Self.diameter, height: Self.diameter)
                .background(Circle().fill(picked == .done ? WatchColors.greenAccent : WatchColors.secondary))
                .overlay {
                    if picked == .failed {
                        Circle().strokeBorder(WatchColors.redAccent, lineWidth: 1)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }

    private func glyph(for status: Status, onFill: Bool = false) -> some View {
        Image(systemName: status == .failed ? "xmark" : "checkmark")
            .font(FTFonts.footnoteBold)
            .foregroundStyle(onFill && status == .done ? WatchColors.textOnAccent : color(for: status))
    }

    private var ringColor: Color {
        status == .open ? WatchColors.separator : color(for: status)
    }

    private func color(for status: Status) -> Color {
        switch status {
        case .open: WatchColors.textSecondary
        case .done: WatchColors.greenAccent
        case .failed: WatchColors.redAccent
        }
    }
}

#if DEBUG
private struct WatchCompletionButtonPreviewHost: View {
    @State private var status = WatchCompletionButton.Status.open

    var body: some View {
        // Tap to check; hold for the done-or-failed choice.
        WatchCompletionButton(status: status) { status = $0 }
            .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

#Preview("Dark") {
    WatchCompletionButtonPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WatchCompletionButtonPreviewHost()
        .preferredColorScheme(.light)
}
#endif
