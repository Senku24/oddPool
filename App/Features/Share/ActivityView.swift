import SwiftUI
import UIKit

/// The system share sheet without Save Image, which would need a Photos permission (ADR 0003). The
/// only UIKit bridge in Share.
struct ActivityView: UIViewControllerRepresentable {
    static let excludedActivities: [UIActivity.ActivityType] = [.saveToCameraRoll]

    let files: [URL]
    /// `true` when something was shared, `false` when the sheet was closed.
    let onFinish: (Bool) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: files, applicationActivities: nil)
        controller.excludedActivityTypes = Self.excludedActivities
        controller.completionWithItemsHandler = { _, completed, _, _ in onFinish(completed) }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
