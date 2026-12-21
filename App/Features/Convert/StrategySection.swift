import OddPoolCore
import SwiftUI

/// The strategy area under the lane (design.md §8): an exact fit; two square panels to pick from;
/// or the picked strategy in full with the other as a one-line tile.
struct StrategySection<Hint: View>: View {
    let model: QuickConvertModel
    let result: QuickConvertResult
    let text: DistanceText
    /// Goes directly under the picked strategy.
    @ViewBuilder let hint: Hint

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects

    var body: some View {
        VStack(alignment: .leading, spacing: Space.gutter) {
            if let selected = model.selected {
                SelectedStrategyPanel(
                    copy: StrategyCopy(converted: selected, text: text), isExactFit: result.fitsExactly)
                hint
                if let other = otherStrategy {
                    OtherStrategyTile(copy: StrategyCopy(converted: other.converted, text: text)) {
                        choose(other.strategy)
                    }
                }
            } else {
                choices
            }
            if result.matchUnavailable {
                MatchUnavailableNotice(
                    set: model.set, pool: model.pool, returnAfterEachRep: model.returnAfterEachRep, text: text)
            }
            if showsLargeChangeNote {
                Text("warning.largeChange").oddFont(.caption).foregroundStyle(Palette.textSecondary)
            }
        }
    }

    @ViewBuilder private var choices: some View {
        let keep = StrategyCopy(converted: result.keep, text: text)
        if result.matchUnavailable || result.strategiesAgree {
            StrategySquarePanel(copy: keep) { choose(.keepReps) }
            if result.strategiesAgree {
                Text("strategy.agree").oddFont(.callout).foregroundStyle(Palette.textSecondary)
            }
        } else {
            let layout =
                dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: Space.gutter))
                : AnyLayout(HStackLayout(alignment: .top, spacing: Space.gutter))
            layout {
                StrategySquarePanel(copy: keep) { choose(.keepReps) }
                StrategySquarePanel(copy: StrategyCopy(converted: result.match, text: text)) { choose(.matchDistance) }
            }
            Text("convert.pick.hint")
                .oddFont(.callout)
                .foregroundStyle(Palette.textSecondary)
                .frame(maxWidth: .infinity)
        }
    }

    /// The strategy not picked, when it differs and is available.
    private var otherStrategy: (strategy: Strategy, converted: ConvertedSet)? {
        guard !result.fitsExactly, !result.matchUnavailable, !result.strategiesAgree, let choice = model.choice else {
            return nil
        }
        let other: Strategy = choice == .keepReps ? .matchDistance : .keepReps
        return (other, result.converted(for: other))
    }

    /// Explains the "Review: over 10%" badge, so it appears only with it.
    private var showsLargeChangeNote: Bool {
        model.selected?.warnings.contains(.largeChange) ?? false
    }

    private func choose(_ strategy: Strategy) {
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        withAnimation(policy.animation(Motion.strategyChange)) { model.choose(strategy) }
        let converted = result.converted(for: strategy)
        AccessibilityNotification.Announcement(StrategyCopy(converted: converted, text: text).announcement).post()
    }
}
