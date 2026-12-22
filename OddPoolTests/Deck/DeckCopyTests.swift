import OddPoolCore
import Testing

@testable import OddPool

/// What Deck and its summary say (design.md §8, strings.md §8 and §13).
@Suite("Deck wording")
struct DeckCopyTests {
    private let text = ConvertFixtures.english

    private func card(_ index: Int) throws -> DeckCardCopy {
        try #require(DeckCardCopy(session: DeckSession(plan: DeckFixtures.plan(), index: index), text: text))
    }

    @Test("The first card is one swim, as planned, with nothing before it")
    func first() throws {
        let card = try card(0)
        #expect(card.count == "Set 1 of 5" && card.plan == "As planned" && !card.isChanged)
        #expect(card.reps == nil && card.lengths == "10" && card.unitLine == "lengths, one swim")
        #expect(card.facts.map(\.value) == ["200\u{00A0}m", "None", "Start"])
        #expect(card.laneTitle == "Ends at Start" && card.laneNote == "Starts at Start" && card.laneDetail == nil)
        #expect(card.before == nil && card.next.text == "Free · 10 × 2 lengths")
    }

    @Test("A changed set marks its reps and names the odd start wall that follows")
    func changed() throws {
        let card = try card(3)
        #expect(card.plan == "Changed from 4 × 25\u{00A0}m" && card.repsChanged)
        #expect(card.reps == "5" && card.lengths == "1" && card.unitLine == "length each rep")
        #expect(card.laneTitle == "Set ends at Far" && card.laneNote == "Rep 1 of 5")
        #expect(card.laneDetail == "Reps alternate walls")
        #expect(card.before?.text == "Back · 4 × 5 lengths")
        #expect(card.next.text == "Easy · 5 lengths · starts at Far")
        #expect(
            card.spoken
                == "Set 4 of 5, Sprint, changed from 4 times 25 metres. 5 reps of 1 length, 20 metres each, 30 seconds rest. Reps alternate walls, ends at the far wall."
        )
    }

    @Test("The last card starts at Far and leads to the summary")
    func last() throws {
        let card = try card(4)
        #expect(card.laneNote == "Starts at Far" && card.lane.startWall == .far && card.finishWall == .start)
        #expect(card.next.text == "Summary of the whole workout")
    }

    @Test("The summary lists each change, the added rest and what stayed the same")
    func summary() throws {
        let plan = try DeckFixtures.plan()
        let copy = SummaryCopy(plan: plan, sets: plan.sets, text: text)
        #expect(copy.changes.map(\.name) == ["Free", "Sprint"])
        #expect(copy.changes[0].from == "8 × 50\u{00A0}m" && copy.changes[0].to == "10 × 40\u{00A0}m")
        #expect(
            copy.changes[0].badges == ["2 extra reps", "Each rep 10\u{00A0}m shorter", "2 extra rest breaks"])
        #expect(
            copy.changes[0].spoken
                == "Free, was 8 times 50 metres, now 10 times 40 metres, 2 extra reps, Each rep 10 metres shorter, 2 extra rest breaks"
        )
        #expect(
            copy.notes == ["In all, that adds 1 minute of rest.", "Warm-up, Back and Easy are as planned."])
    }

    /// A workout of 1 × 100 m with rest typed in.
    private func oneRep() throws -> SavedPlan {
        try SavedPlan(
            title: "One", pool: ConvertFixtures.pool(20),
            rows: [WorkoutRow(label: nil, set: ConvertFixtures.set(reps: 1, metres: 100, rest: 30))],
            strategy: .keepReps, returnAfterEachRep: false, now: DeckFixtures.now)
    }

    @Test("One rep shows no rest, on screen and in VoiceOver")
    func oneRepHasNoRest() throws {
        let card = try #require(DeckCardCopy(session: DeckSession(plan: oneRep()), text: text))
        #expect(card.facts.first { $0.id == .rest }?.value == "None")
        #expect(card.spoken.contains("no rest"))
    }

    @Test("In a yard pool, Deck and the summary say yards to swim and metres as planned")
    func poolUnit() throws {
        let plan = try DeckFixtures.yardPoolPlan()
        let card = try #require(DeckCardCopy(session: DeckSession(plan: plan), text: text))
        #expect(card.facts.first?.value == "100\u{00A0}yd" && card.plan == "Changed from 8 × 100\u{00A0}m")
        #expect(card.spoken.contains("changed from 8 times 100 metres. 8 reps of 4 lengths, 100 yards each"))
        let change = SummaryCopy(plan: plan, sets: plan.sets, text: text).changes[0]
        #expect(change.from == "8 × 100\u{00A0}m" && change.to == "8 × 100\u{00A0}yd")
        #expect(change.badges == ["Each rep 8.56\u{00A0}m shorter"])
        #expect(change.spoken.hasPrefix("Free, was 8 times 100 metres, now 8 times 100 yards"))
    }

    @Test("A saved plan in a yard pool names yards swum and metres planned")
    func savedPoolUnit() throws {
        #expect(
            PlanSpeech.totals(of: try DeckFixtures.yardPoolPlan(), text: text) == [
                "Pool, 25 yards", "40 lengths", "Swim 1,000 yards", "Planned 1,000 metres", "ends at the start wall",
            ])
    }
}
