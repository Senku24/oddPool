import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass

/// Calls `onSwipe` after a sideways swipe anywhere on the screen this is a background of: `true` when the
/// finger moved left, which turns the page forward.
///
/// UIKit, because a SwiftUI drag beside the scroll view would also press the card the finger started on.
/// Once this one begins, the touch is taken away from the cards. Vertical scrolling and switches are left
/// alone. VoiceOver uses the Quick and Workout buttons instead.
struct SidewaysSwipe: UIViewRepresentable {
    let onSwipe: (_ isForward: Bool) -> Void

    func makeCoordinator() -> SidewaysSwipeCoordinator { SidewaysSwipeCoordinator() }

    func makeUIView(context: Context) -> SidewaysSwipeAnchor { SidewaysSwipeAnchor(coordinator: context.coordinator) }

    func updateUIView(_ view: SidewaysSwipeAnchor, context: Context) { context.coordinator.onSwipe = onSwipe }
}

/// Puts the recognizer on the screen's own view while it is in a window.
final class SidewaysSwipeAnchor: UIView {
    private let coordinator: SidewaysSwipeCoordinator

    init(coordinator: SidewaysSwipeCoordinator) {
        self.coordinator = coordinator
        super.init(frame: .zero)
        isUserInteractionEnabled = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        coordinator.pan.view?.removeGestureRecognizer(coordinator.pan)
        guard window != nil else { return }
        screen?.addGestureRecognizer(coordinator.pan)
    }

    private var screen: UIView? {
        var responder: UIResponder? = self
        while let current = responder {
            if let controller = current as? UIViewController { return controller.view }
            responder = current.next
        }
        return nil
    }
}

@MainActor
final class SidewaysSwipeCoordinator: NSObject, UIGestureRecognizerDelegate {
    /// How far the finger goes before the screen changes.
    private static let distance: CGFloat = 48

    var onSwipe: (Bool) -> Void = { _ in }
    let pan = SidewaysPan()
    private var hasSwiped = false

    override init() {
        super.init()
        pan.maximumNumberOfTouches = 1
        pan.delegate = self
        pan.addTarget(self, action: #selector(moved))
    }

    @objc private func moved() {
        if pan.state == .began { hasSwiped = false }
        let moved = pan.translation(in: pan.view).x
        guard !hasSwiped, pan.state == .changed || pan.state == .ended, abs(moved) >= Self.distance else { return }
        hasSwiped = true
        onSwipe(moved < 0)
    }

    func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
        let velocity = pan.velocity(in: pan.view)
        return abs(velocity.x) > abs(velocity.y) * 2
    }

    func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view {
            if current is UIControl { return false }
            view = current.superview
        }
        return true
    }

    func gestureRecognizer(
        _ recognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool { other.view is UIScrollView && other is UIPanGestureRecognizer }
}

/// Once the finger moves sideways, the card under it gives up its press.
final class SidewaysPan: UIPanGestureRecognizer {
    override func canBePrevented(by other: UIGestureRecognizer) -> Bool { false }
}
