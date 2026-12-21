import Testing

@testable import OddPoolCore

@Suite("Package setup")
struct SolverVersionTests {
    @Test("The first solver version is 1")
    func solverVersionStartsAtOne() {
        #expect(SolverVersion.current == 1)
    }
}
