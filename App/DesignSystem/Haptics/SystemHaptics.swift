import UIKit

/// Plays the success haptic through UIKit, unless the Haptics setting is off.
@MainActor
final class SystemHaptics: Haptics {
    private let isEnabled: () -> Bool
    private let generator = UINotificationFeedbackGenerator()

    /// - Parameter isEnabled: reads the Haptics setting at the moment of playing.
    init(isEnabled: @escaping () -> Bool = { true }) {
        self.isEnabled = isEnabled
    }

    func success() {
        guard isEnabled() else { return }
        generator.notificationOccurred(.success)
    }
}
