import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// What the Live Activity may show (ADR 0004).
@Suite("Live Activity content")
struct WorkoutActivityContentTests {
    private let text = ConvertFixtures.english

    @Test("Set 2 shows its figure, rest, finish wall, next set and only finished lengths")
    func middle() throws {
        let session = DeckSession(plan: try DeckFixtures.plan(), index: 1)
        let set = try #require(WorkoutActivityContent.state(for: session, hidesSetNames: false, text: text).current)
        #expect(set.number == 2 && set.name == "Free" && set.reps == 10 && set.distance == "40" && set.unit == "m")
        #expect(set.lengthsPerRep == 2 && set.restSeconds == 15 && set.finishWall == .start)
        #expect(set.lengthsDone == 10 && set.next == "Back 4 × 100\u{00A0}m")
    }

    @Test("The last set has no next; done has no set")
    func lastAndDone() throws {
        var session = DeckSession(plan: try DeckFixtures.plan(), index: 4)
        let last = WorkoutActivityContent.state(for: session, hidesSetNames: false, text: text)
        #expect(last.current?.next == nil && last.current?.lengthsDone == 55)
        session.advance()
        #expect(WorkoutActivityContent.state(for: session, hidesSetNames: false, text: text).current == nil)
    }

    @Test("Hiding names removes every label")
    func hidden() throws {
        let session = DeckSession(plan: try DeckFixtures.plan(), index: 1)
        let set = try #require(WorkoutActivityContent.state(for: session, hidesSetNames: true, text: text).current)
        #expect(set.name == "Set 2" && set.next == "Set 3 4 × 100\u{00A0}m")
    }

    @Test("Attributes and state are Codable and well under ActivityKit's 4 KB limit")
    func size() throws {
        let plan = try DeckFixtures.plan()
        let attributes = WorkoutActivityContent.attributes(for: plan, text: text)
        #expect(attributes.setCount == 5 && attributes.totalLengths == 60 && attributes.pool == "20\u{00A0}m")
        let state = WorkoutActivityContent.state(
            for: DeckSession(plan: plan, index: 1), hidesSetNames: false, text: text)
        let data = try JSONEncoder().encode(state)
        #expect(try JSONDecoder().decode(WorkoutActivityAttributes.ContentState.self, from: data) == state)
        #expect(data.count + (try JSONEncoder().encode(attributes)).count < 1024)
    }

    @Test("Links round-trip; anything else is refused")
    func links() throws {
        let id = UUID()
        for link in [WorkoutLink.deck(id), .summary(id)] {
            #expect(WorkoutLink(try #require(link.url)) == link)
        }
        for bad in ["oddpool://deck/abc", "oddpool://deck", "oddpool://pace/\(id)", "https://deck/\(id)"] {
            #expect(WorkoutLink(try #require(URL(string: bad))) == nil)
        }
    }

    @Test("One rep shows no rest")
    func oneRepHasNoRest() throws {
        let plan = try SavedPlan(
            title: "One", pool: ConvertFixtures.pool(20),
            rows: [WorkoutRow(label: nil, set: ConvertFixtures.set(reps: 1, metres: 100, rest: 30))],
            strategy: .keepReps, returnAfterEachRep: false, now: DeckFixtures.now)
        let state = WorkoutActivityContent.state(for: DeckSession(plan: plan), hidesSetNames: false, text: text)
        #expect(state.current?.restSeconds == 0)
    }

    @Test("Flip stops at the wall the set ends at, for odd and even counts of odd reps")
    func laneEndsWhereTheSetEnds() throws {
        for reps in 1...5 {
            for metres in [20, 40, 60] as [Int64] {
                let plan = try SavedPlan(
                    title: "Lane", pool: ConvertFixtures.pool(20),
                    rows: [WorkoutRow(label: nil, set: ConvertFixtures.set(reps: reps, metres: metres))],
                    strategy: .keepReps, returnAfterEachRep: false, now: DeckFixtures.now)
                let state = WorkoutActivityContent.state(
                    for: DeckSession(plan: plan), hidesSetNames: false, text: text)
                let set = try #require(state.current)
                #expect(set.lane.finish == .wall(set.finishWall))
            }
        }
    }

    @Test("Distances are in the pool's unit")
    func poolUnit() throws {
        let plan = try DeckFixtures.yardPoolPlan()
        let state = WorkoutActivityContent.state(for: DeckSession(plan: plan), hidesSetNames: false, text: text)
        let set = try #require(state.current)
        #expect(set.distance == "100" && set.unit == "yd" && set.spokenDistance == "100 yards")
        #expect(set.next == "Easy 2 × 100\u{00A0}yd")
        let attributes = WorkoutActivityContent.attributes(for: plan, text: text)
        #expect(attributes.totalDistance == "1,000" && attributes.totalUnit == "yd")
    }

    @Test(
        "A very long name is shortened, so ActivityKit's 4 KB limit never leaves an old set on the Lock Screen",
        arguments: ["8 × 50 easy, then ", "🏊🏽‍♀️", "\"\\", "e\u{0301}\u{0302}\u{0303}\u{0304}"])
    func longNames(piece: String) throws {
        let name = String(repeating: piece, count: 2000)
        let plan = try SavedPlan(
            title: "Long", pool: ConvertFixtures.pool(20),
            rows: (0..<3).map { _ in WorkoutRow(label: name, set: try ConvertFixtures.set(reps: 8, metres: 50)) },
            strategy: .keepReps, returnAfterEachRep: false, now: DeckFixtures.now)
        let state = WorkoutActivityContent.state(
            for: DeckSession(plan: plan, index: 1), hidesSetNames: false, text: text)
        let attributes = WorkoutActivityContent.attributes(for: plan, text: text)
        #expect(try JSONEncoder().encode(state).count + JSONEncoder().encode(attributes).count < 4096)
        let shown = try #require(state.current?.name)
        #expect(shown.hasSuffix("…") && name.hasPrefix(shown.dropLast()))
        #expect(plan.sets[0].label == plan.sourceRows[0].label, "The workout itself keeps the whole name")
    }
}
