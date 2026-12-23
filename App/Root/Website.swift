import Foundation

/// The website (site/config.py). The app only ever opens it in the browser, on a tap, and names it on
/// the shared picture.
enum Website {
    static let address = "oddpool.paulnixon.in"
    static let privacyPolicy = URL(string: "https://\(address)/privacy.html")
    static let support = URL(string: "https://\(address)/support.html")
}
