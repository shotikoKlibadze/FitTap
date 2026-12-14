import DesignSystem
import SwiftUI

/// Every finished cardio session, newest first, one row each; a row
/// reports its tap. With nothing logged yet, a single quiet line. The title
/// is in the toolbar.
struct CardioSessionsView: View {
    let items: [CardioSessionItem]
    let onTapSession: (UUID) -> Void

    var body: some View {
        ScrollView {
            if items.isEmpty {
                Text("No cardio logged yet.")
                    .font(FTFonts.body)
                    .foregroundStyle(FTColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(items) { item in
                        CardioSessionRow(item: item) { onTapSession(item.id) }
                    }
                }
            }
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        .background(FTColors.background)
    }
}

#if DEBUG
private struct CardioSessionsViewPreviewHost: View {
    @State private var isEmpty = false

    var body: some View {
        CardioSessionsView(items: isEmpty ? [] : CardioSessionItem.samples) { _ in isEmpty = true }
            .onTapGesture { isEmpty = false }
    }
}

#Preview("Dark") {
    CardioSessionsViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    CardioSessionsViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
