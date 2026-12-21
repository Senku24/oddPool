import SwiftUI

/// Saved workouts could not be opened: the file is kept, with Try again and Share file.
struct RecoveryNotice: View {
    let app: AppModel
    let file: URL

    var body: some View {
        NoticePanel(title: "saved.recovery.title", message: "saved.recovery.body") {
            Button("saved.recovery.retry") { Task { await app.retryRecovery() } }
            ShareLink(item: file) { Text("saved.recovery.share") }
        }
    }
}
