import SwiftUI

/// The scrolling under a ruler: native drag, flick, snap and tap, with nothing drawn.
///
/// UIKit rather than `ScrollView`, because on iOS 17 SwiftUI cannot tell a swimmer's scroll from its own
/// layout, and only the swimmer may change a number.
struct RulerScroller: UIViewRepresentable {
    /// Steps on the ruler.
    let count: Int
    let spacing: CGFloat
    /// Where the number is, in steps. May lie between two.
    let position: CGFloat
    let glidesOnTap: Bool
    let onBegin: () -> Void
    /// The ruler moved by hand; `nil` once it is at rest.
    let onMove: (CGFloat?) -> Void
    /// The swimmer picked a step.
    let onPick: (Int) -> Void

    func makeUIView(context: Context) -> RulerScrollView {
        let view = RulerScrollView()
        view.delegate = context.coordinator
        view.addGestureRecognizer(
            UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tapped)))
        return view
    }

    func updateUIView(_ view: RulerScrollView, context: Context) {
        context.coordinator.ruler = self
        view.set(count: count, spacing: spacing, position: position, moves: !context.coordinator.isMoving)
    }

    func makeCoordinator() -> Coordinator { Coordinator(ruler: self) }

    @MainActor
    final class Coordinator: NSObject, UIScrollViewDelegate {
        var ruler: RulerScroller
        private var drag: RulerDrag?
        private var isGliding = false

        /// By hand; the number then follows the ruler and not the other way round.
        var isMoving: Bool { drag != nil || isGliding }

        init(ruler: RulerScroller) { self.ruler = ruler }

        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            guard let view = scrollView as? RulerScrollView else { return }
            isGliding = false
            // Catching a ruler that is still gliding carries on the same drag.
            if drag == nil { drag = RulerDrag(start: view.currentPosition, count: ruler.count) }
            ruler.onBegin()
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            guard isMoving, let view = scrollView as? RulerScrollView else { return }
            ruler.onMove(view.currentPosition)
            if let index = drag?.move(to: view.currentPosition) { ruler.onPick(index) }
        }

        func scrollViewWillEndDragging(
            _ scrollView: UIScrollView, withVelocity velocity: CGPoint,
            targetContentOffset: UnsafeMutablePointer<CGPoint>
        ) {
            guard let drag, let view = scrollView as? RulerScrollView else { return }
            let target = drag.restingPosition(for: view.position(atOffset: targetContentOffset.pointee.x))
            targetContentOffset.pointee.x = view.offset(for: target)
        }

        func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
            if !decelerate { stop() }
        }

        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) { stop() }

        func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) { stop() }

        @objc func tapped(_ tap: UITapGestureRecognizer) {
            guard let view = tap.view as? RulerScrollView else { return }
            let position = tap.location(in: view).x / view.spacing
            let index = Int(min(max(position.rounded(), 0), CGFloat(ruler.count - 1)))
            ruler.onBegin()
            isGliding = ruler.glidesOnTap && abs(view.currentPosition - CGFloat(index)) > 0.01
            ruler.onPick(index)
            if isGliding { view.setContentOffset(CGPoint(x: view.offset(for: CGFloat(index)), y: 0), animated: true) }
        }

        private func stop() {
            drag = nil
            isGliding = false
            ruler.onMove(nil)
        }
    }
}

/// Scrolls so that the current step is always in the middle.
final class RulerScrollView: UIScrollView {
    private var count = 1
    private(set) var spacing: CGFloat = 1
    private var target: CGFloat = 0
    private var laidOutWidth: CGFloat = 0

    init() {
        super.init(frame: .zero)
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        alwaysBounceHorizontal = true
        scrollsToTop = false
        contentInsetAdjustmentBehavior = .never
        isAccessibilityElement = false
        semanticContentAttribute = .forceLeftToRight
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    /// - Parameter moves: false while the swimmer scrolls, so the ruler is not pulled away.
    func set(count: Int, spacing: CGFloat, position: CGFloat, moves: Bool) {
        let isResized = count != self.count || spacing != self.spacing
        (self.count, self.spacing, target) = (count, spacing, position)
        if isResized { resize() }
        if moves { centre() }
    }

    var currentPosition: CGFloat { position(atOffset: contentOffset.x) }

    func position(atOffset x: CGFloat) -> CGFloat { (x + bounds.width / 2) / spacing }

    func offset(for position: CGFloat) -> CGFloat { position * spacing - bounds.width / 2 }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width != laidOutWidth else { return }
        laidOutWidth = bounds.width
        resize()
        centre()
    }

    private func resize() {
        contentSize = CGSize(width: CGFloat(count - 1) * spacing, height: 1)
        contentInset = UIEdgeInsets(top: 0, left: bounds.width / 2, bottom: 0, right: bounds.width / 2)
    }

    private func centre() {
        let x = offset(for: min(max(target, 0), CGFloat(count - 1)))
        if abs(contentOffset.x - x) > 0.01 { contentOffset = CGPoint(x: x, y: 0) }
    }
}
