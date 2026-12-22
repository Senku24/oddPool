import OddPoolCore
import SwiftUI

/// The strategy area under the lane (design.md §8): an exact fit; or both strategies side by side, before
/// and after the pick, with what the picked one changes underneath.
struct StrategySection<Hint: View>: View {
    let model: QuickConvertModel
    let result: QuickConvertResult
    let text: DistanceText
    /// Goes under both strategies, so they stay side by side for comparing.
    @ViewBuilder let hint: Hint

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects

    var body: some View {
        VStack(alignment: .leading, spacing: Space.gutter) {
            if offersBoth {
                pair
                if let selected = model.selected {
                    StrategyChangesPanel(copy: StrategyCopy(converted: selected, text: text))
                    hint
                } else {
                    Text("convert.pick.hint")
                        .oddFont(.callout)
                        .foregroundStyle(Palette.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            } else if let selected = model.selected {
                SelectedStrategyPanel(
                    copy: StrategyCopy(converted: selected, text: text), isExactFit: result.fitsExactly)
                hint
            } else {
                panel(.keepReps)
                if result.strategiesAgree {
                    Text("strategy.agree").oddFont(.callout).foregroundStyle(Palette.textSecondary)
                }
            }
            if result.matchUnavailable {
                MatchUnavailableNotice(
                    set: model.set, pool: model.pool, returnAfterEachRep: model.returnAfterEachRep, text: text)
            }
        }
    }

    /// Both can be picked and give different results.
    private var offersBoth: Bool {
        !result.fitsExactly && !result.matchUnavailable && !result.strategiesAgree
    }

    /// Stays in place when the pick changes, so the two can be compared by tapping back and forth.
    private var pair: some View {
        let layout =
            dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Space.gutter)) : AnyLayout(HStackLayout(spacing: Space.gutter))
        return layout {
            panel(.keepReps)
            panel(.matchDistance)
        }
        // Equal heights.
        .fixedSize(horizontal: false, vertical: true)
    }

    private func panel(_ strategy: Strategy) -> some View {
        StrategySquarePanel(
            copy: StrategyCopy(converted: result.converted(for: strategy), text: text),
            isSelected: offersBoth && model.choice == strategy
        ) { choose(strategy) }
    }

    private func choose(_ strategy: Strategy) {
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        withAnimation(policy.animation(Motion.strategyChange)) { model.choose(strategy) }
        let converted = result.converted(for: strategy)
        AccessibilityNotification.Announcement(StrategyCopy(converted: converted, text: text).announcement).post()
    }
}
