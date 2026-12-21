import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// The set editor's validation (plan.md §7.2, strings.md §13): typed text stays, errors name the
/// field and its range, and nothing is applied until every field is valid.
@Suite("Set draft")
struct SetDraftTests {
    private let english = Locale(identifier: "en_GB")

    @Test("Starts from the current set's values")
    func startsFromSet() throws {
        let draft = SetDraft(
            row: WorkoutRow(label: nil, set: try ConvertFixtures.set(reps: 8, metres: 50)), locale: english)
        #expect(draft.repsText == "8" && draft.distanceText == "50" && draft.restText == "15")
        #expect(draft.unit == .metres)
    }

    @Test("Valid text becomes a set")
    func valid() throws {
        var draft = SetDraft(
            row: WorkoutRow(label: nil, set: try ConvertFixtures.set(reps: 8, metres: 50)), locale: english)
        draft.repsText = "6"
        draft.distanceText = "33⅓"
        draft.restText = "0"
        let outcome = draft.validate()
        #expect(outcome.errors.isEmpty)
        #expect(outcome.set?.reps == 6)
        #expect(outcome.set?.distancePerRep == .oneThird(ofHundred: .metres))
        #expect(outcome.set?.restSeconds == 0)
    }

    @Test("Each field reports its own error and no set is produced")
    func errors() throws {
        var draft = SetDraft(
            row: WorkoutRow(label: nil, set: try ConvertFixtures.set(reps: 8, metres: 50)), locale: english)
        draft.repsText = "201"
        draft.distanceText = "abc"
        draft.restText = "700"
        let outcome = draft.validate()
        #expect(outcome.set == nil)
        #expect(outcome.errors[.reps] == "Reps must be from 1 to 200.")
        #expect(outcome.errors[.distancePerRep] == "Use digits, like 40 or 33.3.")
        #expect(outcome.errors[.rest] == "Rest runs from 0 to 600 seconds.")
    }

    @Test("Out-of-range and inexact yard distances explain the allowed values")
    func distanceErrors() throws {
        var draft = SetDraft(
            row: WorkoutRow(label: nil, set: try ConvertFixtures.set(reps: 1, metres: 50)), locale: english)
        draft.distanceText = "0"
        #expect(draft.validate().errors[.distancePerRep] == "Enter a distance from 1 m to 10,000 m.")
        draft.unit = .yards
        draft.distanceText = "25.33"
        #expect(draft.validate().errors[.distancePerRep] == "Yards can use .05 steps, like 25.5 or 25.25, or 33⅓.")
        draft.distanceText = "0"
        #expect(draft.validate().errors[.distancePerRep] == "Enter a distance from 1 yd to 10,936 yd.")
    }
}
