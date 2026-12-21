import OddPoolCore
import SwiftUI

/// The pool chip as a button that opens the Pools sheet.
struct PoolChipButton: View {
    let pool: Pool
    let text: DistanceText
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            PoolChip(title: String(localized: "pool.chip \(text.short(pool.length, in: pool.unit))"))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("pool.chip.spoken \(text.spoken(pool.length, in: pool.unit))"))
        .accessibilityHint(Text("pool.chip.hint"))
    }
}
