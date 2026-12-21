import Foundation
import OddPoolCore

/// Where the app leaves the pinned plan for the widget. Extension-safe: both sides use it.
enum WidgetSnapshotFile {
    /// The pinned-plan widget's kind, for reloading it.
    static let widgetKind = "PinnedPlanWidget"

    /// `widget-snapshot.json` in the App Group; `nil` when the group is not set up for this build.
    static var url: URL? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "OddPoolAppGroup") as? String else { return nil }
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)?
            .appending(path: "widget-snapshot.json")
    }

    /// `nil` when nothing is pinned or the file cannot be read.
    static func read(_ file: URL?) -> WidgetSnapshot? {
        guard let file, let data = try? Data(contentsOf: file) else { return nil }
        return try? WidgetSnapshot.decode(from: data)
    }
}
