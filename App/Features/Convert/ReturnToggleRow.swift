import SwiftUI

/// "Return after each rep" with its explanation (strings.md §3). A native switch for both modes.
struct ReturnToggleRow: View {
    let app: AppModel

    var body: some View {
        Toggle(
            isOn: Binding(get: { app.convert.returnAfterEachRep }, set: { app.convert.setReturnAfterEachRep($0) })
        ) {
            VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                Text("return.title").oddFont(.bodyStrong).foregroundStyle(Palette.text)
                Text("return.on").oddFont(.callout).foregroundStyle(Palette.textSecondary)
            }
        }
        .frame(minHeight: Space.hit)
        .padding(.vertical, Space.rhythm)
    }
}
