import SwiftUI

/// The top line of a card that opens something: what it is, and the word for what a tap does. The whole
/// card is the button, so this only looks like one.
struct CardHeader: View {
    let title: LocalizedStringKey
    let action: LocalizedStringKey
    let icon: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm) {
            Text(title).oddFont(.bodyStrong)
            Spacer(minLength: Space.rhythm)
            HStack(spacing: Space.rhythm / 2) {
                Image(systemName: icon).imageScale(.small)
                Text(action)
            }
            .oddFont(.callout)
            .fixedSize()
        }
    }
}
