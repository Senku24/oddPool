import OddPoolCore
import SwiftUI

/// After Done, or from a widget before swimming: the totals and everything that changed from the plan
/// (design.md §8).
struct SummaryView: View {
    let app: AppModel
    let session: DeckSession
    let text: DistanceText
    let onShare: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.gutter) {
                if app.writeFailed { WriteFailedNotice(app: app) }
                header
                TotalsBar(
                    planned: plan.plannedDistance, actual: plan.actualDistance, delta: plan.delta,
                    totalLengths: plan.totalLengths, finishWall: plan.finishWall,
                    plannedUnit: plan.plannedUnit, poolUnit: plan.pool.unit, text: text)
                changes
                if dynamicTypeSize.isAccessibilitySize { actions }
            }
            .padding(.horizontal, Space.margin)
            .padding(.vertical, Space.gutter)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !dynamicTypeSize.isAccessibilitySize {
                actions
                    .padding(.horizontal, Space.margin)
                    .padding(.vertical, Space.gutter)
                    .background { Palette.canvas.ignoresSafeArea() }
            }
        }
        .navigationTitle("summary.title")
    }

    private var plan: SavedPlan { session.plan }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                Text(
                    session.isOverview ? "summary.planned \(session.sets.count)" : "summary.done \(session.sets.count)"
                )
                .oddFont(.heading).accessibilityAddTraits(.isHeader)
                let pool = String(localized: "pool.chip \(text.short(plan.pool.length, in: plan.pool.unit))")
                Text("\(pool) · \(String(localized: "unit.length \(plan.totalLengths)"))")
                    .oddFont(.callout).foregroundStyle(Palette.textSecondary)
            }
            Spacer(minLength: Space.rhythm)
            if !dynamicTypeSize.isAccessibilitySize {
                FlipView(pose: .landing).frame(width: Self.flipWidth, height: Self.flipWidth)
            }
        }
        .foregroundStyle(Palette.text)
    }

    private static let flipWidth: CGFloat = 88

    @ViewBuilder private var changes: some View {
        let copy = SummaryCopy(plan: plan, sets: session.sets, text: text)
        if copy.changes.isEmpty {
            Text("summary.allPlanned").oddFont(.body).foregroundStyle(Palette.text)
        } else {
            Text("summary.changed").oddFont(.callout).foregroundStyle(Palette.textSecondary)
                .accessibilityAddTraits(.isHeader)
            ForEach(copy.changes) { SummaryChangePanel(change: $0) }
            ForEach(copy.notes, id: \.self) { note in
                Text(note).oddFont(.body).foregroundStyle(Palette.text)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: Space.rhythm) {
            if session.isDone { backToLastSet }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Space.gutter) {
                    share.fixedSize(horizontal: true, vertical: false)
                    primary
                }
                VStack(spacing: Space.gutter) {
                    primary
                    share
                }
            }
        }
    }

    private var share: some View {
        Button("share.title", action: onShare).buttonStyle(ComicButtonStyle(kind: .secondary))
    }

    @ViewBuilder private var primary: some View {
        if session.isOverview {
            Button("deck.start") { app.deck.begin(plan) }.buttonStyle(ComicButtonStyle(kind: .go))
        } else {
            Button("action.done", action: app.deck.close).buttonStyle(ComicButtonStyle())
        }
    }

    private var backToLastSet: some View {
        Button(action: app.deck.previous) {
            // Inside the label, so the whole frame takes the tap.
            Label("deck.done.undo", systemImage: "arrow.uturn.backward")
                .oddFont(.callout)
                .frame(minHeight: Space.deckButton)
                .contentShape(.rect)
        }
        .foregroundStyle(Palette.text)
    }
}
