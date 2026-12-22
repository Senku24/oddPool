import OddPoolCore
import SwiftUI

/// Both results for one workout set as a radio choice. Picking the one the workout does not use
/// overrides this set only (design.md §8).
struct SetStrategySection: View {
    /// `nil` while a field is invalid; the results then wait for it.
    let set: SourceSet?
    let pool: Pool
    let workoutStrategy: Strategy
    let returnAfterEachRep: Bool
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
                Text(StrategyCopy.title(for: strategy)).oddFont(.bodyStrong)
                if let result = result(for: strategy) {
                    Text(result.shown).oddFont(.callout).foregroundStyle(Palette.textSecondary)
                }
            }
        }
        .foregroundStyle(Palette.text)
        .frame(maxWidth: .infinity, minHeight: Space.hit, alignment: .leading)
        .contentShape(.rect)
    }

    private func isSelected(_ strategy: Strategy) -> Bool { (override ?? workoutStrategy) == strategy }

    /// "10 × 40 m · 400 m · Matches the plan", or why Match distance is not available.
    private func result(for strategy: Strategy) -> (shown: String, spoken: String)? {
        guard let set,
            let plain = try? SourceSet(
                reps: set.reps, distancePerRep: set.distancePerRep, unit: set.unit, restSeconds: set.restSeconds),
            let converted = try? ConversionEngine.convert(
                plain, in: pool, options: ConversionOptions(strategy: strategy, returnAfterEachRep: returnAfterEachRep))
        else { return nil }
        if converted.usedFallback {
            let shown = String(localized: "workout.row.matchCantFit")
            return (shown, "\(StrategyCopy.title(for: strategy)). \(shown)")
        }
        let copy = StrategyCopy(converted: converted, text: text)
        let outcome =
            switch copy.difference {
            case .matches: String(localized: "strategy.matches")
            case .badge(let badge): badge
            }
        let figure = "\(copy.repsText) × \(copy.repDistanceText)\u{00A0}\(copy.unitText)"
        return ("\(figure) · \(copy.total) · \(outcome)", copy.spokenSummary)
    }
}
