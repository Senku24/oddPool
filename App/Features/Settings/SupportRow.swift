import SwiftUI

/// Support by email. No screen shows the address (owner request); without a mail app, the support page
/// on the website has it.
struct SupportRow: View {
    /// Also on the website's support page (site/config.py).
    private static let email = URL(string: "mailto:nixonpaul.dev@gmail.com")

    @State private var isMailMissing = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            guard let email = Self.email else { return }
            openURL(email) { isAccepted in isMailMissing = !isAccepted }
        } label: {
            HStack {
                Text("settings.support")
                Spacer()
                Image(systemName: "envelope").foregroundStyle(Palette.textSecondary).accessibilityHidden(true)
            }
        }
        .accessibilityHint(Text("settings.support.hint"))
        .alert("settings.support.noMail", isPresented: $isMailMissing) {
            if let page = Website.support {
                Button("settings.support.page") { openURL(page) }
            }
            Button("action.close", role: .cancel) {}
        } message: {
            Text("settings.support.noMail.body")
        }
    }
}
