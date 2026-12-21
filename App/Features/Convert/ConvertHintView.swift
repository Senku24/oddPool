import SwiftUI

/// One of Convert's hints, when it is the one due now.
struct ConvertHintView: View {
    let app: AppModel
    let hint: Hint

    var body: some View {
        let isShown = app.convertHint == hint
        HintSlot(text: text, isShown: isShown) { app.hints.markSeen(hint) }
            .onChange(of: isShown, initial: true) {
                if isShown, hint == .wallsExplained { app.wallsHintAppeared() }
            }
    }

    private var text: String {
        hint == .wallsExplained
            ? String(localized: "hint.walls \(WallText.name(.start)) \(WallText.name(.far))")
            : String(localized: "hint.makeItYours")
    }
}
