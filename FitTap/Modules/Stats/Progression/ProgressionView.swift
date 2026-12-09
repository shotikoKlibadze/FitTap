import DesignSystem
import SwiftUI

/// Every logged exercise in sections by muscle group, as a two-column grid
/// of tiles: its name, its latest best set (the number large) and which way
/// it's going; rising ones get a green wash. The title is in the toolbar.
struct ProgressionView: View {
    let sections: [ProgressionSection]
    let onTapExercise: (UUID) -> Void

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                    // Titles sit on the gutter like the tiles; sections after
                    // the first get a little air above.
                    SectionHeader(title: section.title)
                        .frame(minHeight: 30)
                        .padding(.top, index == 0 ? 0 : 14)
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(section.items) { item in
                            ProgressionTile(item: item) {
                                onTapExercise(item.id)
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
private struct ProgressionViewPreviewHost: View {
    @State private var lastTapped: UUID?

    var body: some View {
        ProgressionView(sections: ProgressionSection.samples) { lastTapped = $0 }
    }
}

#Preview("Dark") {
    ProgressionViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ProgressionViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
