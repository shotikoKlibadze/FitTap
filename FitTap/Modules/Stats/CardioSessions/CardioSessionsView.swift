import DesignSystem
import SwiftUI

/// Every finished cardio session, newest first, grouped by month under a
/// heading with the month's count and distance; one card each, and a card
/// reports its tap. With nothing logged yet, a single quiet line. The title
/// is in the toolbar.
struct CardioSessionsView: View {
    let sections: [CardioMonthSection]
    let onTapSession: (UUID) -> Void

    var body: some View {
        ScrollView {
            if sections.isEmpty {
                Text("No cardio logged yet.")
                    .font(FTFonts.body)
                    .foregroundStyle(FTColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                LazyVStack(alignment: .leading, spacing: 24) {
                    ForEach(sections) { section in
                        VStack(alignment: .leading, spacing: 10) {
                            CardioMonthHeader(title: section.title, summary: section.summary)
                            ForEach(section.items) { item in
                                CardioSessionRow(item: item) { onTapSession(item.id) }
                            }
                        }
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
        CardioSessionsView(sections: isEmpty ? [] : CardioMonthSection.samples) { _ in isEmpty = true }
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
