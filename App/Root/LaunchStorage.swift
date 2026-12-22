import Foundation

/// Where this launch keeps its files. UI tests ask for storage of their own, so they start from a
/// known state, never touch the app's real data and can read what was stored; Release builds have no
/// such switch.
struct LaunchStorage {
    var directory = LibraryStore.defaultDirectory
    var defaults = UserDefaults.standard
    var widgetFile = WidgetSnapshotFile.url

    static var current: LaunchStorage {
        #if DEBUG
            if let path = ProcessInfo.processInfo.environment["ODDPOOL_TEST_STORAGE"],
                let defaults = UserDefaults(suiteName: URL(filePath: path).lastPathComponent)
            {
                #if targetEnvironment(simulator)
                    let directory = URL(filePath: path)
                #else
                    // An iPhone does not let the app write in the test's own folder.
                    let directory = URL.temporaryDirectory.appending(path: URL(filePath: path).lastPathComponent)
                #endif
                return LaunchStorage(
                    directory: directory, defaults: defaults,
                    widgetFile: directory.appending(path: "widget-snapshot.json"))
            }
        #endif
        return LaunchStorage()
    }
}
