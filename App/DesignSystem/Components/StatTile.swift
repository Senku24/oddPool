import SwiftUI

/// A label over a value (design.md §5); the value gets the changed marker when it differs from
/// the plan. Reads as one element.
struct StatTile: View {
    let label: String
    let value: String
    var isChanged = false

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            Text(label).oddFont(.caption).foregroundStyle(Palette.textSecondary)
            ChangedValue(text: value, isChanged: isChanged).oddFont(.bodyStrong)
        }
        .accessibilityElement(children: .combine)
    }
}
