import DesignSystem
import SwiftUI

/// The Stats tab: sections stacked in one scroll under the navigation
/// bar's large title (set on the Screen), each a `SectionHeader` and a
/// card. The bar's fade comes in once the title has shrunk
/// (`largeTitleFade()`). Suggestions, History, Progression, Cardio and
/// Balance. History's calendar months sit in a horizontal scroll, oldest
/// first; tapping one opens that month's list of workouts.
struct StatsView: View {
    let suggestion: StatsSuggestionItem?
    /// Oldest first; the view opens on the last.
    let calendarMonths: [StatsCalendarMonth]
    /// The month the calendar opens on: this one.
    let currentMonthID: Date
    let progressionItems: [StatsProgressionItem]
    let cardioWeekMinutes: Int
    let cardioMonthMinutes: Int
    let balanceItems: [StatsBalanceItem]
    let onTapSuggestionsSeeAll: () -> Void
    let onTapSuggestion: (UUID) -> Void
    let onTapCalendarSeeAll: () -> Void
    /// A month's calendar card, by the month's first day.
    let onTapCalendarMonth: (Date) -> Void
    let onTapProgressionSeeAll: () -> Void
    let onTapProgression: (UUID) -> Void
    let onTapBalance: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                if let suggestion {
                    sectionTitle("Suggestions", isFirst: true, seeAllAction: onTapSuggestionsSeeAll)
                    SuggestionCard(title: suggestion.title, message: suggestion.message) {
                        onTapSuggestion(suggestion.id)
                    }
                }
                sectionTitle("History", isFirst: suggestion == nil, seeAllAction: onTapCalendarSeeAll)
                calendarPager
                sectionTitle("Progression", seeAllAction: onTapProgressionSeeAll)
                StatsProgressionCard(items: progressionItems, onTap: onTapProgression)
                sectionTitle("Cardio")
                CardioSummaryCard(weekMinutes: cardioWeekMinutes, monthMinutes: cardioMonthMinutes)
                sectionTitle("Balance")
                StatsBalanceCard(items: balanceItems, onTap: onTapBalance)
            }
            // As on Workouts: the same gap under the large title.
            .padding(.top)
        }
        .contentMargins(.horizontal, gutter, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        .largeTitleFade()
        .background(FTColors.background)
    }

    /// The months side by side in a horizontal scroll, one card wide each,
    /// snapping to a card. The scroll runs the full screen width, so cards
    /// slide to the edges; its content margins rest each card on the gutter,
    /// and a gap of one gutter keeps the neighbours just off screen.
    /// The month the calendar settles on. Starts on this month.
    @State private var visibleMonth: Date?
    /// Where the swipe is, in months (2.4 between the third and fourth);
    /// the dots follow it as the finger moves.
    @State private var monthPosition: Double?

    private var calendarPager: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: gutter) {
                    ForEach(calendarMonths) { month in
                        Button { onTapCalendarMonth(month.id) } label: {
                            StatsCalendarCard(month: month)
                        }
                        .buttonStyle(.plain)
                        .containerRelativeFrame(.horizontal)
                        // As on the Home week strip: a month shrinks a little
                        // as it leaves and grows back as it settles, so the
                        // swipe reads as depth, not a slide.
                        .scrollTransition(axis: .horizontal) { content, phase in
                            content
                                .scaleEffect(1 - abs(phase.value) * 0.12)
                                .opacity(1 - abs(phase.value) * 0.3)
                        }
                    }
                }
                .scrollTargetLayout()
                // Room above and below the cards so their shadow isn't cut by
                // the scroll view's clip.
                .padding(.vertical, shadowRoom)
            }
            .contentMargins(.horizontal, gutter, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $visibleMonth)
            // One page is a card plus the gap: the scroll width less a gutter.
            .onScrollGeometryChange(for: Double.self) { geometry in
                let page = max(1, geometry.containerSize.width - gutter)
                return (geometry.contentOffset.x + geometry.contentInsets.leading) / page
            } action: { _, position in
                monthPosition = position
            }
            .scrollIndicators(.hidden)
            // Out of the screen gutter to the edges.
            .padding(.horizontal, -gutter)
            // The room above overlaps the title's spacing instead of adding to it.
            .padding(.top, -shadowRoom)
            .onAppear {
                if visibleMonth == nil { visibleMonth = currentMonthID }
            }
            PageDots(count: calendarMonths.count, position: monthPosition ?? Double(visibleMonthIndex))
        }
    }

    private var visibleMonthIndex: Int {
        calendarMonths.firstIndex { $0.id == (visibleMonth ?? currentMonthID) } ?? 0
    }

    /// The screen gutter.
    private let gutter: CGFloat = 16

    /// Room for a card's shadow (radius 9, 3 pt down) inside a scroll clip.
    private let shadowRoom: CGFloat = 12

    /// Titles line up with the cards on the 16 pt gutter. Sections after the
    /// first get a little air above their title.
    private func sectionTitle(_ title: String, isFirst: Bool = false, seeAllAction: (() -> Void)? = nil) -> some View {
        SectionHeader(title: title, seeAllAction: seeAllAction)
            .frame(minHeight: 30)
            .padding(.top, isFirst ? 0 : 8)
    }
}

#if DEBUG
private struct StatsViewPreviewHost: View {
    var body: some View {
        NavigationStack {
            StatsView(
                suggestion: .sample,
                calendarMonths: StatsCalendarMonth.samples,
                currentMonthID: StatsCalendarMonth.samples.last?.id ?? .now,
                progressionItems: StatsProgressionItem.samples,
                cardioWeekMinutes: 34,
                cardioMonthMinutes: 85,
                balanceItems: StatsBalanceItem.samples,
                onTapSuggestionsSeeAll: {},
                onTapSuggestion: { _ in },
                onTapCalendarSeeAll: {},
                onTapCalendarMonth: { _ in },
                onTapProgressionSeeAll: {},
                onTapProgression: { _ in },
                onTapBalance: { _ in },
            )
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .scrollEdgeEffectHidden(true, for: .top)
        }
    }
}
#Preview("Dark") {
    StatsViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    StatsViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
