import OddPoolCore
import SwiftUI

/// The big figure and its three facts on Water. Speaks for the whole card.
struct DeckHeroPanel: View {
    let copy: DeckCardCopy

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            ViewThatFits(in: .horizontal) {
                figure.oddFont(.deckHero)
                figure.oddFont(.hero)
                figure.oddFont(.panelHero)
            }
            Text(copy.unitLine).oddFont(.heading)
            Rectangle().fill(Palette.onFill.opacity(0.3)).frame(height: 1)
            if dynamicTypeSize.isAccessibilitySize { factRows } else { factColumns }
        }
        .foregroundStyle(Palette.onFill)
        .padding(Space.margin)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface(fill: Palette.selected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(copy.spoken)
        .accessibilityAddTraits(.isHeader)
    }

    private var figure: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm) {
            if let reps = copy.reps {
                ChangedValue(text: reps, isChanged: copy.repsChanged)
                Text(verbatim: "×")
            }
            // With more than one rep, the plan line and the facts tell of a changed distance.
            ChangedValue(text: copy.lengths, isChanged: copy.lengthsChanged && copy.reps == nil)
        }
        .fixedSize()
    }

    private var factColumns: some View {
        HStack(alignment: .top, spacing: Space.gutter) {
            ForEach(copy.facts) { fact in
                VStack(alignment: .leading, spacing: 0) {
                    Text(fact.title).oddFont(.caption)
                    value(fact).oddFont(.heading).lineLimit(1).minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var factRows: some View {
        ForEach(copy.facts) { fact in
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(fact.title).oddFont(.callout)
                    Spacer(minLength: Space.gutter)
                    value(fact).oddFont(.bodyStrong)
                }
                VStack(alignment: .leading) {
                    Text(fact.title).oddFont(.callout)
                    value(fact).oddFont(.bodyStrong)
                }
            }
        }
    }

    @ViewBuilder private func value(_ fact: DeckCardCopy.Fact) -> some View {
        if fact.id == .endsAt {
            HStack(spacing: Space.rhythm / 2) {
                Image(systemName: copy.finishWall == .start ? "arrow.left" : "arrow.right").imageScale(.small)
                Text(fact.value)
            }
        } else {
            Text(fact.value)
        }
    }
}

/// Deck's lane: one rep from the wall this set starts at. Silent, because the hero says it all.
struct DeckLanePanel: View {
    let copy: DeckCardCopy

    var body: some View {
        LanePanel(
            route: copy.lane, title: copy.laneTitle, note: copy.laneNote, detail: copy.laneDetail,
            spokenLabel: copy.spoken
        )
        .accessibilityHidden(true)
    }
}
