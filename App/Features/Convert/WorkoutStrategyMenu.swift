import OddPoolCore
import SwiftUI

/// The chip beside the pool chip: what to keep when a part does not fit the pool.
struct WorkoutStrategyMenu: View {
    let strategy: Strategy
    let onSelect: (Strategy) -> Void

    var body: some View {
        Menu {
            Picker("workout.strategy", selection: Binding(get: { strategy }, set: { onSelect($0) })) {
                ForEach(Strategy.allCases, id: \.self) { Text(StrategyCopy.title(for: $0)).tag($0) }
            }
        } label: {
            HStack(spacing: Space.rhythm / 2) {
                Text(StrategyCopy.title(for: strategy))
                Image(systemName: "chevron.down").imageScale(.small).fontWeight(.bold)
            }
        }
        .buttonStyle(ChipButtonStyle())
        .accessibilityLabel(Text("workout.strategy"))
        .accessibilityValue(StrategyCopy.title(for: strategy))
    }
}
