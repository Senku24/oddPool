import SwiftUI

/// Support by email. The address is always readable, for phones without a mail app.
struct SupportRow: View {
    /// Also on the website's support page (site/config.py).
    static let address = "nixonpaul.dev@gmail.com"

    @State private var isMailMissing = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            guard let url = URL(string: "mailto:\(Self.address)") else { return }
            openURL(url) { isAccepted in isMailMissing = !isAccepted }
        } label: {
            LabeledContent {
                Image(systemName: "arrow.up.right").accessibilityHidden(true)
            } label: {
                Text("settings.support")
                Text(verbatim: Self.address).foregroundStyle(Palette.textSecondary)
            }
        }
        .accessibilityHint(Text("settings.support.hint"))
        .alert("settings.support.noMail", isPresented: $isMailMissing) {
            Button("settings.support.copy") { UIPasteboard.general.string = Self.address }
            Button("action.close", role: .cancel) {}
        } message: {
            Text(verbatim: Self.address)
        }
    }
}
