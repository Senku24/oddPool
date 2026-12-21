import Foundation
import Testing

@testable import OddPool

/// What the hints remember, and where (design/onboarding/onboarding-plan.md §5).
@MainActor
@Suite("Hint coordinator")
struct HintCoordinatorTests {
    private let defaults = HintFixtures.defaults()

    @Test("Nothing shows before the files were read; a first launch then arms every hint")
    func firstLaunch() {
        let hints = HintCoordinator(defaults: defaults)
        #expect(Hint.allCases.allSatisfy { !hints.isAvailable($0) })
        hints.start(hasExistingData: false)
        #expect(Hint.allCases.allSatisfy(hints.isAvailable))
        #expect(defaults.stringArray(forKey: HintCoordinator.seenKey) == [])
    }

    @Test("A phone that already has data but no hint record gets no hints")
    func restoredData() {
        let hints = HintCoordinator(defaults: defaults)
        hints.start(hasExistingData: true)
        #expect(Hint.allCases.allSatisfy { !hints.isAvailable($0) })
        #expect(defaults.stringArray(forKey: HintCoordinator.seenKey)?.count == Hint.allCases.count)
    }

    @Test("A seen hint never returns, also after a relaunch with data")
    func remembersSeen() {
        let hints = HintCoordinator(defaults: defaults)
        hints.start(hasExistingData: false)
        hints.markSeen(.makeItYours)
        hints.markSeen(.makeItYours)
        #expect(defaults.stringArray(forKey: HintCoordinator.seenKey) == ["makeItYours"])
        let later = HintCoordinator(defaults: defaults)
        later.start(hasExistingData: true)
        #expect(!later.isAvailable(.makeItYours) && later.isAvailable(.savedMenu))
    }

    @Test("Turning hints off hides them all and keeps the record; Show hints again clears it")
    func settings() {
        let hints = HintCoordinator(defaults: defaults)
        hints.start(hasExistingData: false)
        hints.markSeen(.makeItYours)
        hints.setEnabled(false)
        #expect(Hint.allCases.allSatisfy { !hints.isAvailable($0) })
        #expect(!HintCoordinator(defaults: defaults).isEnabled)
        hints.setEnabled(true)
        #expect(!hints.isAvailable(.makeItYours) && hints.isAvailable(.wallsExplained))
        hints.replay()
        #expect(hints.isAvailable(.makeItYours))
    }

    @Test("Hints from a newer app version are ignored but kept")
    func unknownIdentifier() {
        defaults.set(["fromTheFuture"], forKey: HintCoordinator.seenKey)
        let hints = HintCoordinator(defaults: defaults)
        hints.start(hasExistingData: true)
        #expect(Hint.allCases.allSatisfy(hints.isAvailable))
        hints.markSeen(.savedMenu)
        #expect(defaults.stringArray(forKey: HintCoordinator.seenKey) == ["fromTheFuture", "savedMenu"])
    }

    @Test("Erasing removes both keys and arms the hints again")
    func erase() {
        let hints = HintCoordinator(defaults: defaults)
        hints.start(hasExistingData: true)
        hints.setEnabled(false)
        hints.erase()
        #expect(defaults.object(forKey: HintCoordinator.enabledKey) == nil)
        #expect(hints.isEnabled && Hint.allCases.allSatisfy(hints.isAvailable))
    }
}
