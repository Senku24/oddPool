import Foundation
import OddPoolCore
import Testing

@testable import OddPool

@Suite("Custom pool")
struct CustomPoolDraftTests {
    private let english = Locale(identifier: "en_GB")

    private func ticks(_ text: String, _ unit: LengthUnit = .metres, locale: String = "en_GB") throws -> Int64 {
        try CustomPoolDraft(lengthText: text, unit: unit).pool(locale: Locale(identifier: locale)).get().length.ticks
    }

    @Test("33, 33.3 and 33⅓ are three different pools; decimal commas work")
    func distinct() throws {
        #expect(try ticks("33") == 9_900_000)
        #expect(try ticks("33.3") == 9_990_000)
        #expect(try ticks("33⅓") == 10_000_000)
        #expect(try ticks("33,3", locale: "de_DE") == 9_990_000)
    }

    @Test("Errors name the allowed range")
    func errors() {
        let error = { (text: String, unit: LengthUnit) -> String? in
            guard case .failure(let error) = CustomPoolDraft(lengthText: text, unit: unit).pool(locale: english) else {
                return nil
            }
            return error.message
        }
        #expect(error("4", .metres) == "Pools run from 5 m to 100 m.")
        #expect(error("101", .metres) == "Pools run from 5 m to 100 m.")
        #expect(error("5", .yards) == "Pools run from 5.5 yd to 109 yd.")
        #expect(error("", .metres) == "Use digits, like 40 or 33.3.")
        #expect(error("25", .yards) == nil)
    }

    @Test("Typing any of the three shows what 100 m becomes in each")
    func lookalikes() {
        let rows = CustomPoolDraft(lengthText: "33.3").lookalikes(locale: english)
        #expect(rows.map(\.lengths) == [3, 3, 3])
        #expect(rows.map { ConvertFixtures.english.number($0.actual, in: .metres) } == ["99", "99.9", "100"])
        #expect(rows.map(\.isTyped) == [false, true, false])
        #expect(CustomPoolDraft(lengthText: "25").lookalikes(locale: english).isEmpty)
    }
}
