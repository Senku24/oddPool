import SwiftUI

/// "Return after each rep" with its explanation (strings.md §3). A native switch.
struct ReturnToggleRow: View {
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                Text("return.title").oddFont(.bodyStrong).foregroundStyle(Palette.text)
                Text("return.on").oddFont(.callout).foregroundStyle(Palette.textSecondary)
            }
        }
        .frame(minHeight: Space.hit)
        .padding(.vertical, Space.rhythm)
    }
}
