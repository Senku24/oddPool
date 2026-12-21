import OddPoolCore
import SwiftUI

/// After a pin: the widget as it will look, and how to add it (design.md §8 Pin). The steps are open
/// the first time and one tap away later.
struct PinDoneSheet: View {
    let done: PinDone
    let onClose: () -> Void

    @State private var showsSteps: Bool
    @State private var height: CGFloat = 0
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let previewSize: CGFloat = 158
    private static let previewCorner: CGFloat = 26

    init(done: PinDone, onClose: @escaping () -> Void) {
        self.done = done
        self.onClose = onClose
        _showsSteps = State(initialValue: done.showsSteps)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.margin) {
                Text("pin.done.title").oddFont(.heading).accessibilityAddTraits(.isHeader)
                let layout =
                    dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: Space.margin))
                    : AnyLayout(HStackLayout(alignment: .center, spacing: Space.margin))
                layout {
                    preview
                    if showsSteps {
                        steps
                    } else {
                        Button("pin.done.showSteps") { showsSteps = true }.buttonStyle(ChipButtonStyle())
                    }
                }
                if let replaced = done.replacedTitle {
                    Text("pin.done.replaced \(replaced)").oddFont(.callout).foregroundStyle(Palette.textSecondary)
                }
                Button("action.done", action: onClose).buttonStyle(ComicButtonStyle())
            }
            .foregroundStyle(Palette.text)
            .padding(Space.margin)
            .padding(.top, Space.rhythm)
            .background {
                GeometryReader { proxy in
                    Color.clear.onChange(of: proxy.size.height, initial: true) { _, new in height = new }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background { Palette.canvas.ignoresSafeArea() }
        .presentationDetents(height > 0 ? [.height(height)] : [.medium])
        .presentationDragIndicator(.visible)
    }

    private var preview: some View {
        let shape = RoundedRectangle(cornerRadius: Self.previewCorner, style: .continuous)
        return PinnedPlanSmallView(
            snapshot: WidgetSnapshot(plan: done.plan, text: DistanceText(locale: locale), now: done.plan.updatedAt)
        )
        .padding(Space.margin)
        .frame(width: Self.previewSize, height: Self.previewSize)
        .background { PinnedPlanBackground() }
        .clipShape(shape)
        .overlay { shape.strokeBorder(Palette.outline, lineWidth: Space.outlineThin) }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: Space.gutter) {
            step(1, "pin.done.step1")
            // iOS 17 has a plus button there; later versions have an Edit menu, which can be an icon only.
            if #available(iOS 18, *) { step(2, "pin.done.step2") } else { step(2, "pin.done.step2.ios17") }
            step(3, "pin.done.step3")
        }
    }

    private func step(_ number: Int, _ text: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm) {
            Text(number, format: .number)
                .oddFont(.caption)
                .foregroundStyle(Palette.onFill)
                .padding(Space.rhythm / 2)
                .frame(minWidth: Space.badgeHeight, minHeight: Space.badgeHeight)
                .background(Palette.action, in: .circle)
                .overlay { Circle().strokeBorder(Palette.Brand.ink, lineWidth: Space.outlineThin) }
            Text(text).oddFont(.callout).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
