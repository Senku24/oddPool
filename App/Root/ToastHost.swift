import SwiftUI

/// Shows the app's current toast and removes it after a while: 3.2 s, or 6 s with Undo.
/// With VoiceOver on, an Undo toast stays until it is used or the draft changes.
struct ToastHost: View {
    let app: AppModel

    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn

    private static let plainDuration = Duration.milliseconds(3200)
    private static let undoDuration = Duration.seconds(6)

    var body: some View {
        if let toast = app.toast {
            ToastView(
                message: toast.message, actionTitle: toast.undo == nil ? nil : "workout.undo", action: app.undo
            )
            .transition(.opacity)
            .task(id: toast.id) {
                AccessibilityNotification.Announcement(toast.message).post()
                if toast.undo != nil && isVoiceOverOn { return }
                try? await Task.sleep(for: toast.undo == nil ? Self.plainDuration : Self.undoDuration)
                if !Task.isCancelled { app.dismissToast(toast.id) }
            }
        }
    }
}
