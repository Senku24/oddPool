import SwiftUI

/// A message pill above the bottom actions, with an optional action (design.md §5).
struct ToastView: View {
    let message: String
    var actionTitle: LocalizedStringKey?
    var action: () -> Void = {}

    var body: some View {
        HStack(spacing: Space.gutter) {
            Text(message).oddFont(.callout).foregroundStyle(Palette.Brand.paper)
            Spacer(minLength: 0)
            if let actionTitle {
                Button(action: action) {
                    // Inside the label, so the whole frame takes the tap.
                    Text(actionTitle)
                        .oddFont(.bodyStrong)
                        .foregroundStyle(Palette.Brand.cap)
                        .frame(minWidth: Space.hit, minHeight: Space.hit)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Space.margin)
        .frame(maxWidth: .infinity, minHeight: Space.deckButton)
        .background(Palette.Brand.ink, in: .rect(cornerRadius: Space.corner, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Space.corner, style: .continuous)
                .strokeBorder(Palette.outline, lineWidth: Space.outlineThin)
        }
    }
}
