import Foundation
import Testing

@testable import OddPool

/// Checks the shipped Info.plist against plan.md P2-07 and Apple_Guidelines.md §1.
@Suite("App configuration")
struct AppConfigurationTests {
    private let info = Bundle.main.infoDictionary ?? [:]

    @Test("Registers the oddpool URL scheme for widget deep links")
    func registersURLScheme() throws {
        let types = try #require(info["CFBundleURLTypes"] as? [[String: Any]])
        let schemes = types.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
        #expect(schemes == ["oddpool"])
    }

    @Test("Declares no non-exempt encryption")
    func declaresNoEncryption() {
        #expect(info["ITSAppUsesNonExemptEncryption"] as? Bool == false)
    }

    @Test("Requests no privacy-sensitive permissions")
    func requestsNoPermissions() {
        let usageKeys = info.keys.filter { $0.hasSuffix("UsageDescription") }
        #expect(usageKeys.isEmpty)
    }

    @Test("Declares no background modes (Guideline 2.5.4)")
    func hasNoBackgroundModes() {
        #expect(info["UIBackgroundModes"] == nil)
    }
}
