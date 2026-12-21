import Foundation
import Testing

@testable import OddPoolCore

@Suite("Locale-aware input parser (P3-02)")
struct NumberInputParserTests {
    let english = NumberInputParser(locale: Locale(identifier: "en_US"))
    let german = NumberInputParser(locale: Locale(identifier: "de_DE"))
    let french = NumberInputParser(locale: Locale(identifier: "fr_FR"))

    @Test("Decimal metres become exact ticks")
    func decimals() throws {
        #expect(try english.distance(from: "17.5", unit: .metres).ticks == 5_250_000)
        #expect(try english.distance(from: "0.01", unit: .metres).ticks == 3_000)
        #expect(try english.distance(from: " 50 ", unit: .metres).ticks == 15_000_000)
    }

    @Test("33, 33.3 and 33⅓ are three different pools")
    func thirds() throws {
        #expect(try english.distance(from: "33", unit: .metres).ticks == 9_900_000)
        #expect(try english.distance(from: "33.3", unit: .metres).ticks == 9_990_000)
        #expect(try english.distance(from: "33⅓", unit: .metres).ticks == 10_000_000)
        #expect(try english.distance(from: "33⅓", unit: .yards).ticks == 9_144_000)
        #expect(try english.distance(from: "33 ⅓", unit: .metres).ticks == 10_000_000)
        #expect(try english.distance(from: "66⅔", unit: .metres).ticks == 20_000_000)
    }

    @Test("Decimal comma locales use their own separators")
    func decimalComma() throws {
        #expect(try german.distance(from: "17,5", unit: .metres).ticks == 5_250_000)
        #expect(try german.distance(from: "1.000", unit: .metres).ticks == 300_000_000)
        #expect(try french.distance(from: "17,5", unit: .metres).ticks == 5_250_000)
        #expect(try french.distance(from: "1\u{202F}000", unit: .metres).ticks == 300_000_000)
        #expect(try french.distance(from: "1 000", unit: .metres).ticks == 300_000_000)
    }

    @Test("Grouping separators must sit between groups of three")
    func grouping() throws {
        #expect(try english.distance(from: "1,000", unit: .metres).ticks == 300_000_000)
        #expect(try english.distance(from: "10,000.5", unit: .metres).ticks == 3_000_150_000)
        // "17,5" in English is a typo for 17.5, never 175.
        #expect(throws: ValidationError.notANumber) { try english.distance(from: "17,5", unit: .metres) }
        #expect(throws: ValidationError.notANumber) { try english.distance(from: ",100", unit: .metres) }
        #expect(throws: ValidationError.notANumber) { try english.distance(from: "1,00,0", unit: .metres) }
    }

    @Test("Blank, negative and malformed input is rejected, never clamped")
    func rejects() {
        #expect(throws: ValidationError.empty) { try english.distance(from: "", unit: .metres) }
        #expect(throws: ValidationError.empty) { try english.distance(from: "   ", unit: .metres) }
        #expect(throws: ValidationError.negative) { try english.distance(from: "-5", unit: .metres) }
        #expect(throws: ValidationError.negative) { try english.distance(from: "−5", unit: .metres) }
        #expect(throws: ValidationError.notANumber) { try english.distance(from: "abc", unit: .metres) }
        #expect(throws: ValidationError.notANumber) { try english.distance(from: "+5", unit: .metres) }
        #expect(throws: ValidationError.notANumber) { try english.distance(from: "1.2.3", unit: .metres) }
        #expect(throws: ValidationError.notANumber) { try english.distance(from: "5.", unit: .metres) }
        #expect(throws: ValidationError.notANumber) { try english.distance(from: "⅓", unit: .metres) }
        #expect(throws: ValidationError.notANumber) { try english.distance(from: "33.5⅓", unit: .metres) }
        #expect(throws: ValidationError.tooManyDecimals(maximum: 2)) {
            try english.distance(from: "17.505", unit: .metres)
        }
    }

    @Test("Huge input reports overflow")
    func overflow() {
        #expect(throws: ValidationError.overflow) {
            try english.distance(from: "99999999999999999999", unit: .metres)
        }
        #expect(throws: ValidationError.overflow) { try english.wholeNumber(from: "99999999999999999999") }
    }

    @Test("Yard hundredths that are not exact in ticks are rejected (ADR 0005)")
    func yardPrecision() throws {
        #expect(try english.distance(from: "25.5", unit: .yards).ticks == 6_995_160)
        #expect(try english.distance(from: "12.25", unit: .yards).ticks == 3_360_420)
        #expect(throws: ValidationError.notExactInYards) { try english.distance(from: "25.33", unit: .yards) }
    }

    @Test("Whole numbers for reps and rest")
    func wholeNumbers() throws {
        #expect(try english.wholeNumber(from: "8") == 8)
        #expect(try english.wholeNumber(from: "1,000") == 1_000)
        #expect(try english.wholeNumber(from: "0") == 0)
        #expect(throws: ValidationError.notWholeNumber) { try english.wholeNumber(from: "2.5") }
        #expect(throws: ValidationError.notWholeNumber) { try german.wholeNumber(from: "2,5") }
        #expect(throws: ValidationError.notWholeNumber) { try english.wholeNumber(from: "2⅓") }
        #expect(throws: ValidationError.empty) { try english.wholeNumber(from: "") }
        #expect(throws: ValidationError.negative) { try english.wholeNumber(from: "-1") }
    }
}
