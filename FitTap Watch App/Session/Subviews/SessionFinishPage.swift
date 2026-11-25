import DesignFonts
import SwiftUI

/// The session's last page: how many sets were checked, then Finish Workout
/// and Cancel Workout. Cancel asks first, in place: the page turns into
/// "Nothing you checked will be saved" with Yes, Cancel and Keep Going. The
/// buttons sit at the bottom when there's room, and the page scrolls when
/// there isn't.
struct SessionFinishPage: View {
    /// "6 of 7 sets checked".
    let checkedText: String
    let onTapFinish: () -> Void
    /// Called only once the user has confirmed.
    let onTapCancel: () -> Void

    @State private var isConfirmingCancel = false

    var body: some View {
        ViewThatFits(in: .vertical) {
            VStack(alignment: .leading, spacing: 6) {
                note
                Spacer(minLength: 0)
                buttons
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    note
                    buttons
                }
            }
            .scrollIndicators(.hidden)
        }
        .animation(.smooth(duration: 0.2), value: isConfirmingCancel)
    }

    private var note: some View {
        Text(isConfirmingCancel ? "Nothing you checked will be saved." : checkedText)
            .font(FTFonts.footnote)
            .foregroundStyle(WatchColors.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
            // In line with the header's words above it.
            .padding(.horizontal, 8)
    }

    private var buttons: some View {
        SessionFinishButtons(
            isConfirmingCancel: isConfirmingCancel,
            onTapFinish: onTapFinish,
            onTapCancel: { isConfirmingCancel = true },
            onConfirmCancel: onTapCancel,
            onKeepGoing: { isConfirmingCancel = false },
        )
    }
}

/// The two ways out of a session, or, while Cancel is being confirmed, the
/// two answers to it.
///
/// Cancel Workout is the bottom button, and its "Yes, Cancel" appears on
/// top: a second tap in the same spot lands on Keep Going, so tapping twice
/// by accident never throws a workout away.
private struct SessionFinishButtons: View {
    let isConfirmingCancel: Bool
    let onTapFinish: () -> Void
    let onTapCancel: () -> Void
    let onConfirmCancel: () -> Void
    let onKeepGoing: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            if isConfirmingCancel {
                WatchPillButton(title: "Yes, Cancel", style: .destructive, action: onConfirmCancel)
                WatchPillButton(title: "Keep Going", action: onKeepGoing)
            } else {
                WatchPillButton(title: "Finish Workout", action: onTapFinish)
                WatchPillButton(title: "Cancel Workout", style: .destructive, action: onTapCancel)
            }
        }
    }
}

#if DEBUG
private struct SessionFinishPagePreviewHost: View {
    @State private var note = "6 of 7 sets checked"

    var body: some View {
        SessionFinishPage(
            checkedText: note,
            onTapFinish: { note = "Finished" },
            onTapCancel: { note = "Cancelled" },
        )
    }
}

#Preview("Dark") {
    SessionFinishPagePreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionFinishPagePreviewHost()
        .preferredColorScheme(.light)
}
#endif
