import SwiftUI

/// The privacy policy inside the app, so it can be read offline (Apple_Guidelines.md §2, 5.1.1).
/// The website's policy (site/pages/privacy.html) must say the same.
struct PrivacyScreen: View {
    private let sections: [(title: LocalizedStringKey, text: LocalizedStringKey)] = [
        ("privacy.collect.title", "privacy.collect.body"),
        ("privacy.phone.title", "privacy.phone.body"),
        ("privacy.others.title", "privacy.others.body"),
        ("privacy.delete.title", "privacy.delete.body"),
        ("privacy.apple.title", "privacy.apple.body"),
        ("privacy.email.title", "privacy.email.body"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.margin) {
                ForEach(sections.indices, id: \.self) { index in
                    VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                        Text(sections[index].title).oddFont(.heading).accessibilityAddTraits(.isHeader)
                        Text(sections[index].text).oddFont(.body).textSelection(.enabled)
                    }
                }
                if let policy = Website.privacyPolicy {
                    Link(destination: policy) {
                        Label("privacy.full", systemImage: "arrow.up.right").oddFont(.bodyStrong).underline()
                            .frame(minHeight: Space.hit).contentShape(.rect)
                    }
                    .accessibilityHint(Text("privacy.full.hint"))
                }
            }
            .foregroundStyle(Palette.text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Space.margin)
        }
        .background { Palette.canvas.ignoresSafeArea() }
        .paperTopBar(hasHalftone: false)
        .navigationTitle("settings.privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}
