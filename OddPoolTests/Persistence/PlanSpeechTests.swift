import OddPoolCore
import Testing

@testable import OddPool

/// What VoiceOver says for a saved workout (design.md §12.1). Runs in en_GB.
@Suite("Saved workout, spoken")
struct PlanSpeechTests {
    private let text = ConvertFixtures.english

    @Test("A plan that matches says its distance once, with long units")
    func matching() throws {
        #expect(
            PlanSpeech.totals(of: try DeckFixtures.plan(), text: text)
                == ["Pool, 20 metres", "60 lengths", "1,200 metres", "ends at the start wall"])
    }

    @Test("A plan that differs says what is swum and what was planned")
    func different() throws {
        #expect(
            PlanSpeech.totals(of: try DeckFixtures.plan(strategy: .keepReps), text: text)
                == [
                    "Pool, 20 metres", "55 lengths", "Swim 1,100 metres", "Planned 1,200 metres",
                    "ends at the far wall",
                ])
    }
}
