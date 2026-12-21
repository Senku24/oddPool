import SwiftUI

/// A save did not reach storage: the changes are still in memory, and Try again writes them.
struct WriteFailedNotice: View {
    let app: AppModel

    var body: some View {
        NoticePanel(title: "saved.write.failed") {
            Button("saved.write.retry") { Task { await app.retryWrites() } }
        }
    }
}
