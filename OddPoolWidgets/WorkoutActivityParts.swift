import AppIntents
import OddPoolCore
import SwiftUI

/// Goggles and the set's name.
struct WorkoutNameLabel: View {
    let current: WorkoutActivityAttributes.CurrentSet?

    var body: some View {
        HStack(spacing: Space.rhythm / 2) {
            GogglesMark()
            if let current { Text(current.name) } else { Text("live.done.title") }
        }
        .oddFont(.callout)
        .lineLimit(1)
    }
}

/// "Set 2/5" at the island's trailing edge.
struct WorkoutCountLabel: View {
    let attributes: WorkoutActivityAttributes
    let current: WorkoutActivityAttributes.CurrentSet?

    var body: some View {
        Group {
            if let current {
                Text("live.set \(current.number) \(attributes.setCount)")
            } else {
                Text(verbatim: "\(attributes.totalDistance)\u{00A0}\(attributes.totalUnit)")
            }
        }
        .oddFont(.callout)
        .lineLimit(1)
        .foregroundStyle(Palette.Brand.paper)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// "10 × 40 m" with a small unit.
struct WorkoutFigure: View {
    let set: WorkoutActivityAttributes.CurrentSet

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) {
            Text(WorkoutActivityText.figure(set)).oddFont(.panelHero)
            Text(set.unit).oddFont(.bodyStrong)
        }
    }
}

/// "← Ends at Start": an arrow and the wall in words.
struct WorkoutFinishLabel: View {
    let wall: Wall

    var body: some View {
        HStack(spacing: Space.rhythm / 2) {
            if wall == .start { Image(systemName: "arrow.left").imageScale(.small) }
            Text(WorkoutActivityText.endsAt(wall))
            if wall == .far { Image(systemName: "arrow.right").imageScale(.small) }
        }
    }
}

/// The one control: Next set, or Done on the last. It names its set, so a second tap cannot skip one.
struct NextSetButton: View {
    let attributes: WorkoutActivityAttributes
    let set: WorkoutActivityAttributes.CurrentSet
    /// The comic outline shows on the Lock Screen; on black it would vanish.
    let hasOutline: Bool

    var body: some View {
        Button(intent: NextSetIntent(workoutId: attributes.workoutId, setNumber: set.number)) {
            Text(set.number == attributes.setCount ? "live.button.done" : "live.button.next")
                .oddFont(.bodyStrong)
                .foregroundStyle(Palette.Brand.ink)
                .padding(.horizontal, Space.margin)
                .frame(minHeight: Space.hit)
                .background(Palette.Brand.cap, in: .capsule)
                .overlay {
                    if hasOutline { Capsule().strokeBorder(Palette.Brand.ink, lineWidth: Space.outline) }
                }
        }
        .buttonStyle(.plain)
        .fixedSize()
    }
}

/// One rep as a thin lane: Start on the left, Far on the right, Flip where it ends.
struct WorkoutLaneStrip: View {
    let set: WorkoutActivityAttributes.CurrentSet
    let onBlack: Bool

    private static let height: CGFloat = 24
    private static let wallWidth: CGFloat = 4
    private static let inset: CGFloat = 26

    var body: some View {
        GeometryReader { proxy in
            let route = LaneRoute(lengths: set.lengthsPerRep, startingAt: set.startWall)
            let area = CGRect(origin: .zero, size: proxy.size)
            let geometry = LaneRouteGeometry(route: route, in: area.insetBy(dx: Self.inset, dy: Self.height * 0.27))
            let end = geometry.point(at: 1)
            geometry.path
                .stroke(line, style: StrokeStyle(lineWidth: Space.outlineThin, lineCap: .round, lineJoin: .round))
            HStack {
                wall
                Spacer()
                wall
            }
            .padding(.horizontal, Space.rhythm)
            .frame(maxHeight: .infinity)
            FlipView(pose: .landing, facesLeft: route.rows.last?.towardFar == false)
                .frame(width: Self.height, height: Self.height)
                .position(x: end.x, y: area.midY)
        }
        .frame(height: Self.height)
        .background(onBlack ? Palette.Brand.water.opacity(0.18) : Palette.Brand.water, in: .capsule)
        .overlay {
            if !onBlack { Capsule().strokeBorder(Palette.Brand.ink, lineWidth: Space.outlineThin) }
        }
        .accessibilityHidden(true)
    }

    private var line: Color { onBlack ? Palette.Brand.water : Palette.Brand.ink }

    private var wall: some View {
        Capsule().fill(onBlack ? Palette.Brand.paper : Palette.Brand.ink)
            .frame(width: Self.wallWidth, height: Self.height * 0.6)
    }
}
