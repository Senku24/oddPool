import SwiftUI

extension View {
    /// Shows a running workout full screen, over this view.
    ///
    /// SwiftUI closes an open sheet when the view below it presents something else, and typed text goes
    /// with it. So a Convert sheet shows Deck itself, and the root only does while no such sheet is open.
    func deckCover(app: AppModel, isActive: Bool = true) -> some View {
        // Constant: Deck closes only through its own buttons.
        fullScreenCover(item: .constant(isActive ? app.deck.session : nil)) { DeckScreen(app: app, session: $0) }
    }
}
