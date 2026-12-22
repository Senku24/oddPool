import OddPoolCore
import SwiftUI

/// Metres or yards, side by side. VoiceOver says the whole word.
struct UnitPicker: View {
    let title: LocalizedStringKey
    @Binding var unit: LengthUnit

    var body: some View {
        Picker(title, selection: $unit) {
            Text("unit.metre.short").accessibilityLabel(Text("unit.metre.name")).tag(LengthUnit.metres)
            Text("unit.yard.short").accessibilityLabel(Text("unit.yard.name")).tag(LengthUnit.yards)
        }
        .pickerStyle(.segmented)
    }
}
