import DesignSystem
import SwiftUI

/// Swipe left on an exercise card to delete it — attached only while
/// editing.
///
/// Reading a workout, the card must not carry swipe actions at all: their
/// horizontal pan claims a touch that starts on the card, so the edge swipe
/// back fails whenever the thumb lands on a card instead of the gap between
/// them. Hit testing off on the card doesn't help; the pan belongs to the row.
///
/// > Important: Switch the whole modifier, not the button inside
/// > `.swipeActions { }` — an `if` in that builder leaves the swipe with
/// > nothing to reveal.
struct DeleteSwipeAction: ViewModifier {
    let isEnabled: Bool
    let onDelete: () -> Void

    func body(content: Content) -> some View {
        if isEnabled {
            content.swipeActions(edge: .trailing) {
                Button(role: .destructive) {
                    withAnimation(.smooth(duration: 0.25)) { onDelete() }
                } label: {
                    Label { Text("Delete") } icon: { FTIcons.trash }
                        // Just the icon, centred; "Delete" stays for VoiceOver.
                        .labelStyle(.iconOnly)
                }
            }
        } else {
            content
        }
    }
}
