import OddPoolCore
import SwiftUI

/// The pool chip as a menu of preset pools. Custom and named pools come with the Pools sheet (P5-06).
struct PoolMenu: View {
    let pool: Pool
    let text: DistanceText
    let onSelect: (Pool) -> Void

    var body: some View {
        Menu {
            ForEach(PoolPresets.all, id: \.self) { preset in
                Button {
                    onSelect(preset)
                } label: {
                    if preset == pool {
                        Label(title(for: preset), systemImage: "checkmark")
                    } else {
                        Text(title(for: preset))
                    }
                }
            }
        } label: {
            PoolChip(title: title(for: pool))
        }
        .accessibilityLabel(Text("pool.chip.spoken \(text.spoken(pool.length, in: pool.unit))"))
        .accessibilityHint(Text("pool.chip.hint"))
    }

    private func title(for pool: Pool) -> String {
        String(localized: "pool.chip \(text.short(pool.length, in: pool.unit))")
    }
}
