import SwiftUI
import WidgetKit

/// The Lock Screen card, on Paper or Night. iOS allows it 160 pt, so large text drops the lane.
struct WorkoutLockScreenView: View {
    let attributes: WorkoutActivityAttributes
    let current: WorkoutActivityAttributes.CurrentSet?
    let isStale: Bool

    var body: some View {
        Group {
            if let current { swimming(current) } else { WorkoutDoneView(attributes: attributes) }
        }
        .foregroundStyle(Palette.text)
        .padding(.horizontal, Space.margin)
        .padding(.vertical, Space.gutter)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .frame(maxWidth: .infinity)
        // Painted here, not left to the system's tint: the Lock Screen may show the card in dark while the
        // tint is resolved in light, and the text would be lost on it.
        .background(Palette.canvas)
    }

    private func swimming(_ set: WorkoutActivityAttributes.CurrentSet) -> some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            HStack {
                WorkoutNameLabel(current: set)
                Spacer(minLength: Space.rhythm)
                Text("live.progress \(set.lengthsDone) \(attributes.totalLengths)")
                    .oddFont(.caption).foregroundStyle(Palette.textSecondary)
            }
            HStack(spacing: Space.gutter) {
                VStack(alignment: .leading, spacing: 0) {
                    WorkoutFigure(set: set)
                    Text(
                        "\(Text("live.set \(set.number) \(attributes.setCount)").bold()) · \(WorkoutActivityText.each(set))"
                    )
                    .oddFont(.callout)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(WorkoutActivityText.spoken(attributes, set))
                Spacer(minLength: 0)
                if !isStale { NextSetButton(attributes: attributes, set: set, hasOutline: true) }
            }
            WorkoutLaneStrip(set: set, onBlack: false)
            HStack {
                Text(WorkoutActivityText.next(set)).foregroundStyle(Palette.textSecondary)
                Spacer(minLength: Space.rhythm)
                WorkoutFinishLabel(wall: set.finishWall)
            }
            .oddFont(.caption)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}

/// "Workout done", up for 15 minutes.
struct WorkoutDoneView: View {
    let attributes: WorkoutActivityAttributes

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            HStack {
                GogglesMark()
                Text("live.done.title").oddFont(.bodyStrong)
                Spacer(minLength: Space.rhythm)
                Image(systemName: "checkmark.circle.fill").imageScale(.large).accessibilityHidden(true)
            }
            HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) {
                Text(attributes.totalDistance).oddFont(.panelHero)
                Text(attributes.totalUnit).oddFont(.heading)
            }
            HStack {
                Text("live.done.body \(attributes.totalLengths) \(attributes.pool)")
                Spacer(minLength: Space.rhythm)
                WorkoutFinishLabel(wall: attributes.finishWall)
            }
            .oddFont(.callout)
            Text("live.done.footer").oddFont(.caption).opacity(0.8)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .accessibilityElement(children: .combine)
    }
}
