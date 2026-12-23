import Foundation

/// The version people see in the App Store and in Settings, such as "1.0.1".
enum AppVersion {
    static var current: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }
}
