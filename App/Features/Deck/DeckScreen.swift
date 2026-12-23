import SwiftUI

/// Deck, full screen: one part at a time, then the summary (app.md §04, design.md §8).
struct DeckScreen: View {
    let app: AppModel
    /// Passed in rather than read from the model, so the last card stays while Deck closes.
    let session: DeckSession

    @State private var isConfirmingEnd = false
    @State private var shareRequest: SavedPlan?
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            Group {
                if session.isDone || session.isOverview {
                    SummaryView(app: app, session: session, text: text) { shareRequest = session.plan }
                } else if let copy = DeckCardCopy(session: session, text: text) {
                    DeckCardView(app: app, session: session, copy: copy)
                }
            }
            .background { ScreenBackground() }
            .paperTopBar()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(session.isSwimming ? "deck.end.action" : "action.close", systemImage: "xmark") {
                        if session.isSwimming { isConfirmingEnd = true } else { app.deck.close() }
                    }
                }
            }
        }
        .tint(Palette.text)
        .overlay {
            if app.deck.isStampShown {
                StampView(text: String(localized: "deck.done.stamp"), onFinished: app.deck.clearStamp)
            }
        }
        .alert("deck.end.title", isPresented: $isConfirmingEnd) {
            Button("deck.end.action", role: .destructive) { app.deck.close() }
            Button("deck.end.keep", role: .cancel) {}
        } message: {
            Text("deck.end.body")
        }
        .alert("deck.resume.title", isPresented: isAskingToResume) {
            Button("deck.resume.over", action: app.deck.startOver)
            Button("deck.resume.resume", action: app.deck.resume).keyboardShortcut(.defaultAction)
        } message: {
            Text(resumeMessage)
        }
        .shareFlow(request: $shareRequest)
    }

    private var text: DistanceText { DistanceText(locale: locale) }

    /// Only the two buttons answer the question, so there is nothing to set.
    private var isAskingToResume: Binding<Bool> {
        Binding(get: { app.deck.resumeIndex != nil }, set: { _ in })
    }

    private var resumeMessage: String {
        guard let index = app.deck.resumeIndex, session.sets.indices.contains(index) else { return "" }
        let set = session.sets[index]
        let name = SetText.name(set.label, position: set.position)
        return set.label == nil
            ? String(localized: "deck.resume.body.unnamed \(set.position) \(session.sets.count)")
            : String(localized: "deck.resume.body \(set.position) \(session.sets.count) \(name)")
    }
}
