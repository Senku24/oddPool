import OddPoolCore
import SwiftUI

/// Both ways to fit one part of the workout, as a radio choice. Picking the one the workout does not use
/// overrides this part only (design.md §8).
struct SetStrategySection: View {
    /// `nil` while a field is invalid; the results then wait for it.
    let set: SourceSet?
    let pool: Pool
    let workoutStrategy: Strategy
    let returnAfterEachRep: Bool
    let startWall: Wall
    let text: DistanceText
    @Binding var override: Strategy?

    var body: some View {
        Section {
            ForEach(Strategy.allCases, id: \.self) { strategy in
                Button {
                    override = strategy == workoutStrategy ? nil : strategy
                } label: {
                    row(strategy)
                }
                .accessibilityLabel(result(for: strategy)?.spoken ?? StrategyCopy.title(for: strategy))
                .accessibilityAddTraits(isSelected(strategy) ? .isSelected : [])
            }
            if override != nil {
                Button("workout.override.reset") { override = nil }
            }
        } header: {
            FormNote("workout.row.strategy")
        } footer: {
            FormNote("strategy.override")
        }
    }

    private func row(_ strategy: Strategy) -> some View {
        HStack(spacing: Space.gutter) {
            Image(systemName: isSelected(strategy) ? "checkmark.circle.fill" : "circle")
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                let result = result(for: strategy)
                Text(result?.title ?? StrategyCopy.title(for: strategy)).oddFont(.bodyStrong)
                if let result {
                    Text(result.shown).oddFont(.callout).foregroundStyle(Palette.textSecondary)
                }
            }
        }
        .foregroundStyle(Palette.text)
        .frame(maxWidth: .infinity, minHeight: Space.hit, alignment: .leading)
        .contentShape(.rect)
    }

    private func isSelected(_ strategy: Strategy) -> Bool { (override ?? workoutStrategy) == strategy }

    private func result(for strategy: Strategy) -> SetStrategyCopy? {
        guard let set else { return nil }
        return SetStrategyCopy(
            set: set, strategy: strategy, pool: pool, returnAfterEachRep: returnAfterEachRep, startWall: startWall,
            text: text)
    }
}
