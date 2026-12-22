import Foundation

/// The public pages (site/config.py). The app only ever opens them in the browser, on a tap.
enum Website {
    static let privacyPolicy = URL(string: "https://oddpool.paulnixon.in/privacy.html")
    static let support = URL(string: "https://oddpool.paulnixon.in/support.html")
}
