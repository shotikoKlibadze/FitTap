import DesignSystem
import SwiftUI

/// Weeks as horizontally paged rows of seven day cells, with page dots below.
/// The owner holds which week is showing and which day is selected; tapping
/// the selected day again clears the selection. One green ring marks the
/// selected day and slides across the week to the next tapped cell.
///
/// The strip runs the full screen width so cells slide all the way to the
/// edges while paging; its own content margins put each resting week on the
/// screen gutter. The owner pulls it out of its gutter by `edgeInset`.
struct WeekStrip: View {
    /// The screen gutter — the owner pads the strip by minus this, and the
    /// strip insets its weeks by it.
    static let edgeInset: CGFloat = 16

    let weeks: [WeekStripWeek]
    @Binding var currentWeek: WeekStripWeek.ID?
    @Binding var selectedDay: WeekStripDay.ID?
    /// Each change flashes the selection ring white for a moment — "you're
    /// already here".
    let flashTrigger: Int

    init(
        weeks: [WeekStripWeek],
        currentWeek: Binding<WeekStripWeek.ID?>,
        selectedDay: Binding<WeekStripDay.ID?>,
        flashTrigger: Int = 0,
    ) {
        self.weeks = weeks
        _currentWeek = currentWeek
        _selectedDay = selectedDay
        self.flashTrigger = flashTrigger
    }

    /// The ring is mid-flash.
    @State private var isFlashing = false

    /// Where the strip is scrolled. Scroll updates land without an
    /// animation, so the strip republishes them to `currentWeek` inside one —
    /// the dots and everything the owner derives from the week then animate.
    @State private var position = ScrollPosition(idType: WeekStripWeek.ID.self)

    /// Only a swipe changes the week; positions reported while the strip is
    /// idle come from layout, not the user.
    @State private var scrollPhase: ScrollPhase = .idle

    @Namespace private var cells

    /// Room under the cells for their shadows before the row clips, which
    /// doubles as the gap to the dots.
    private let shadowRoom: CGFloat = 14

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal) {
                // A gap of one inset between weeks, so at rest the neighbours
                // sit just off screen and nothing peeks in.
                LazyHStack(spacing: Self.edgeInset) {
                    ForEach(weeks) { week in
                        HStack(spacing: 6) {
                            ForEach(week.days) { day in
                                WeekStripDayCell(
                                    day: day.number,
                                    title: day.title,
                                    dotColor: day.dotColor,
                                    status: day.status,
                                ) {
                                    select(day.id)
                                }
                                // Every cell is a source; the ring reads whichever matches.
                                .matchedGeometryEffect(id: day.id, in: cells, isSource: true)
                            }
                        }
                        .overlay { selectionRing(in: week) }
                        .frame(height: WeekStripDayCell.height + shadowRoom, alignment: .top)
                        .containerRelativeFrame(.horizontal)
                        // A week shrinks a little as it leaves and grows back
                        // as it settles, so paging reads as depth, not a slide.
                        .scrollTransition(axis: .horizontal) { content, phase in
                            content
                                .scaleEffect(1 - abs(phase.value) * 0.12)
                                .opacity(1 - abs(phase.value) * 0.3)
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, Self.edgeInset, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            // Centre-anchored: the week reported is the one under the centre.
            .scrollPosition($position, anchor: .center)
            .scrollIndicators(.hidden)
            .onScrollPhaseChange { _, phase in
                scrollPhase = phase
                // The swipe has settled: make sure its last page counts.
                if phase == .idle { publish(scrolledWeek) }
            }
            // A starting position set before the scroll view has a width is
            // dropped, and the strip opens on its first week. So the strip
            // scrolls to the current week itself once it has one (and again
            // after any resize).
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                guard width > 0, let currentWeek else { return }
                position.scrollTo(id: currentWeek, anchor: .center)
            }
            StretchPageDots(count: weeks.count, current: currentIndex)
        }
        .onChange(of: scrolledWeek) { _, week in
            if scrollPhase == .interacting || scrollPhase == .decelerating {
                publish(week)
            }
        }
        .onChange(of: currentWeek) { _, week in
            // The owner moved the week itself; scroll there.
            guard let week, week != scrolledWeek else { return }
            withAnimation(.smooth(duration: 0.45)) {
                position.scrollTo(id: week, anchor: .center)
            }
        }
        .onChange(of: flashTrigger) {
            withAnimation(.easeOut(duration: 0.12)) { isFlashing = true }
            Task {
                try? await Task.sleep(for: .milliseconds(220))
                withAnimation(.easeIn(duration: 0.3)) { isFlashing = false }
            }
        }
    }

    /// The page the scroll view is on.
    private var scrolledWeek: WeekStripWeek.ID? {
        position.viewID(type: WeekStripWeek.ID.self)
    }

    /// Hands a page the user swiped to up to the owner.
    private func publish(_ week: WeekStripWeek.ID?) {
        guard let week, week != currentWeek else { return }
        withAnimation(.smooth(duration: 0.3)) {
            currentWeek = week
        }
    }

    private var currentIndex: Int {
        weeks.firstIndex { $0.id == currentWeek } ?? 0
    }

    private func select(_ day: WeekStripDay.ID) {
        withAnimation(.smooth(duration: 0.35)) {
            selectedDay = selectedDay == day ? nil : day
        }
    }

    /// The one ring in this week's row, laid over the selected cell. It is
    /// never a source, so moving the selection only changes which cell's
    /// geometry it reads — and the ring glides there.
    @ViewBuilder
    private func selectionRing(in week: WeekStripWeek) -> some View {
        if let selectedDay, week.days.contains(where: { $0.id == selectedDay }) {
            WeekStripDayCell.shape
                .strokeBorder(isFlashing ? FTColors.textPrimary : FTColors.greenAccent, lineWidth: 2)
                .matchedGeometryEffect(id: selectedDay, in: cells, isSource: false)
                .allowsHitTesting(false)
                .transition(.opacity)
        }
    }
}

#if DEBUG
private struct WeekStripPreviewHost: View {
    @State private var currentWeek: WeekStripWeek.ID? = WeekStripWeek.samples[1].id
    @State private var selectedDay: WeekStripDay.ID? = WeekStripWeek.samples[1].days[1].id

    var body: some View {
        WeekStrip(weeks: WeekStripWeek.samples, currentWeek: $currentWeek, selectedDay: $selectedDay)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    WeekStripPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WeekStripPreviewHost()
        .preferredColorScheme(.light)
}
#endif
