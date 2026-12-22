import SwiftUI

/// One set with its progress and the two 56 pt buttons, in portrait or landscape.
struct DeckCardView: View {
    let app: AppModel
    let session: DeckSession
    let copy: DeckCardCopy

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects

    private var isLandscape: Bool { verticalSizeClass == .compact }

    var body: some View {
        VStack(spacing: Space.gutter) {
            DeckProgressBar(position: session.index, count: session.sets.count)
            if isLandscape { landscape } else { portrait }
        }
        .padding(.horizontal, Space.margin)
        .padding(.top, Space.rhythm)
        .padding(.bottom, Space.gutter)
        .navigationTitle(isLandscape ? copy.title : "")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Text(copy.count).oddFont(.callout).fixedSize().padding(.horizontal, Space.rhythm)
                    .accessibilityHidden(true)
            }
        }
        // The button keeps VoiceOver's focus, so the new card is read out instead.
        .onChange(of: session.index) { AccessibilityNotification.Announcement(copy.spoken).post() }
    }

    private var portrait: some View {
        VStack(spacing: Space.gutter) {
            sliding {
                ViewThatFits(in: .vertical) {
                    DeckCardContent(app: app, copy: copy, showsBefore: true)
                    DeckCardContent(app: app, copy: copy, showsBefore: false)
                    ScrollView { DeckCardContent(app: app, copy: copy, showsBefore: true) }
                        .scrollBounceBehavior(.basedOnSize)
                }
            }
            if session.index == 0 { firstNote }
            DeckButtons(deck: app.deck, session: session)
        }
    }

    private var landscape: some View {
        HStack(alignment: .top, spacing: Space.margin) {
            sliding {
                ViewThatFits(in: .vertical) {
                    hero
                    ScrollView { hero }.scrollBounceBehavior(.basedOnSize)
                }
            }
            VStack(spacing: Space.gutter) {
                ViewThatFits(in: .vertical) {
                    DeckLanePanel(copy: copy)
                    // A small phone has no room for the lane. What comes next is below the fold there, so it
                    // takes the lane's place; VoiceOver already reads it on the card.
                    nextLine.frame(maxWidth: .infinity, alignment: .leading).accessibilityHidden(true)
                    Color.clear.frame(height: 0)
                }
                Spacer(minLength: 0)
                DeckButtons(deck: app.deck, session: session)
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            if app.writeFailed { WriteFailedNotice(app: app) }
            DeckPlanLine(copy: copy)
            DeckHeroPanel(copy: copy)
            nextLine
            if session.index == 0 { firstNote }
        }
        .padding(.bottom, Space.shadow)
    }

    private var nextLine: some View {
        Text(copy.next.line).oddFont(.callout).foregroundStyle(Palette.textSecondary)
    }

    private var firstNote: some View {
        Text("deck.firstNote").oddFont(.callout).foregroundStyle(Palette.textSecondary)
            .multilineTextAlignment(.center)
    }

    /// Slides cards in the direction of travel; cross-fades with motion reduced (design.md §9).
    private func sliding(@ViewBuilder _ content: () -> some View) -> some View {
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        return ZStack(alignment: .top) {
            content()
                .id(session.index)
                .transition(DeckSlide(deck: app.deck, crossFades: policy.usesFallbacks))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .animation(Motion.deckNext, value: session.index)
    }
}

/// Moves the old card out and the new one in, the same way. The direction is read from the model
/// while animating, because a leaving view keeps the transition it was last drawn with.
private struct DeckSlide: Transition {
    let deck: DeckModel
    let crossFades: Bool

    func body(content: Content, phase: TransitionPhase) -> some View {
        let forward = deck.session?.isMovingForward ?? true
        let widths = crossFades ? 0 : (forward ? -phase.value : phase.value)
        content
            .visualEffect { view, proxy in view.offset(x: widths * (proxy.size.width + Space.margin * 2)) }
            .opacity(crossFades && !phase.isIdentity ? 0 : 1)
    }
}
