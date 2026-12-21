import SwiftUI

/// The expanded island below its name and set count. The island is always black.
struct WorkoutExpandedView: View {
    let attributes: WorkoutActivityAttributes
    let current: WorkoutActivityAttributes.CurrentSet?
    let isStale: Bool

    var body: some View {
        Group {
            if let current { swimming(current) } else { done }
        }
        .foregroundStyle(Palette.Brand.paper)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, Space.rhythm / 2)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func swimming(_ set: WorkoutActivityAttributes.CurrentSet) -> some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            HStack(spacing: Space.gutter) {
                VStack(alignment: .leading, spacing: 0) {
                    WorkoutFigure(set: set)
                    Text(WorkoutActivityText.each(set)).oddFont(.caption)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(WorkoutActivityText.spoken(attributes, set))
                Spacer(minLength: 0)
                if !isStale { NextSetButton(attributes: attributes, set: set, hasOutline: false) }
            }
            WorkoutLaneStrip(set: set, onBlack: true)
            HStack {
                Text("live.progress \(set.lengthsDone) \(attributes.totalLengths)")
                Spacer(minLength: Space.rhythm)
                WorkoutFinishLabel(wall: set.finishWall).foregroundStyle(Palette.Brand.water)
            }
            .oddFont(.caption)
        }
    }

    private var done: some View {
        HStack {
            Text("live.done.body \(attributes.totalLengths) \(attributes.pool)")
            Spacer(minLength: Space.rhythm)
            WorkoutFinishLabel(wall: attributes.finishWall).foregroundStyle(Palette.Brand.water)
        }
        .oddFont(.callout)
        .padding(.vertical, Space.rhythm)
    }
}

/// "2/5" beside the camera; a check mark once done.
struct WorkoutCompactCount: View {
    let attributes: WorkoutActivityAttributes
    let current: WorkoutActivityAttributes.CurrentSet?

    var body: some View {
        Group {
            if let current {
                Text(verbatim: "\(current.number)/\(attributes.setCount)")
                    .accessibilityLabel(Text("live.spoken.compact \(current.number) \(attributes.setCount)"))
            } else {
                Image(systemName: "checkmark.circle.fill").accessibilityLabel(Text("live.done.title"))
            }
        }
        .oddFont(.callout)
        .foregroundStyle(Palette.Brand.water)
        .dynamicTypeSize(...DynamicTypeSize.large)
    }
}

/// The set number in a ring of sets finished, when another app shares the island.
struct WorkoutMinimalView: View {
    let attributes: WorkoutActivityAttributes
    let current: WorkoutActivityAttributes.CurrentSet?

    private static let line: CGFloat = 2.5

    var body: some View {
        if let current {
            ZStack {
                Circle().stroke(Palette.Brand.water.opacity(0.3), lineWidth: Self.line)
                Circle()
                    .trim(from: 0, to: CGFloat(current.number) / CGFloat(max(attributes.setCount, 1)))
                    .stroke(Palette.Brand.water, style: StrokeStyle(lineWidth: Self.line, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(verbatim: "\(current.number)").oddFont(.caption).foregroundStyle(Palette.Brand.water)
                    .minimumScaleFactor(0.6)
            }
            .padding(Self.line / 2)
            .dynamicTypeSize(...DynamicTypeSize.large)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("live.spoken.compact \(current.number) \(attributes.setCount)"))
        } else {
            WorkoutCompactCount(attributes: attributes, current: nil)
        }
    }
}
