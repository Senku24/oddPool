import OddPoolCore
import SwiftUI

/// How to swim the set in this pool (design.md §8): two cards to pick from, or the only fit.
struct StrategySection: View {
    let model: QuickConvertModel
    let result: QuickConvertResult
    let text: DistanceText

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects

    var body: some View {
        VStack(alignment: .leading, spacing: Space.gutter) {
            if result.isSettled {
                OnlyFitCard(copy: copy(result.keep, heading: result.settledHeading))
                if result.matchUnavailable {
                    MatchUnavailableNotice(
                        set: model.set, pool: model.pool, returnAfterEachRep: model.returnAfterEachRep, text: text)
                }
            } else {
                Text("convert.pick.title").oddFont(.heading).foregroundStyle(Palette.text)
                    .accessibilityAddTraits(.isHeader)
                pair
            }
        }
    }

    /// Stays in place when the pick changes, so the two can be compared by tapping back and forth.
    private var pair: some View {
        let layout =
            dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Space.gutter)) : AnyLayout(HStackLayout(spacing: Space.gutter))
        return layout {
            card(.keepReps)
            card(.matchDistance)
        }
        // Equal heights.
        .fixedSize(horizontal: false, vertical: true)
    }

    private func card(_ strategy: Strategy) -> some View {
        StrategyCard(copy: copy(result.converted(for: strategy)), isSelected: model.choice == strategy) {
            choose(strategy)
        }
    }

    private func copy(_ converted: ConvertedSet, heading: String? = nil) -> StrategyCopy {
        StrategyCopy(converted: converted, pool: model.pool, heading: heading, text: text)
    }

    private func choose(_ strategy: Strategy) {
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        withAnimation(policy.animation(Motion.strategyChange)) { model.choose(strategy) }
        let converted = result.converted(for: strategy)
        AccessibilityNotification.Announcement(copy(converted).announcement).post()
    }
}
