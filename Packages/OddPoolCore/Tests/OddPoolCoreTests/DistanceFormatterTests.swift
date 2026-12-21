import Foundation
import Testing

@testable import OddPoolCore

@Suite("Display formatter (P3-09)")
struct DistanceFormatterTests {
    let english = DistanceFormatter(locale: Locale(identifier: "en_US"))
    let german = DistanceFormatter(locale: Locale(identifier: "de_DE"))

    @Test("Exact values show without ≈, with locale grouping and decimals")
    func exact() throws {
        #expect(
            english.format(Distance(ticks: 299_250_000), in: .metres)
                == FormattedDistance(text: "997.5", isApproximate: false))
        #expect(english.format(try .whole(1_200, .metres), in: .metres).text == "1,200")
        #expect(english.format(try .whole(100, .yards), in: .metres).text == "91.44")
        #expect(german.format(Distance(ticks: 5_250_000), in: .metres).text == "17,5")
        #expect(german.format(try .whole(1_200, .metres), in: .metres).text == "1.200")
    }

    @Test("Thirds show as ⅓ and ⅔, exactly")
    func thirds() {
        #expect(
            english.format(.oneThird(ofHundred: .metres), in: .metres)
                == FormattedDistance(text: "33⅓", isApproximate: false))
        #expect(english.format(Distance(ticks: 20_000_000), in: .metres).text == "66⅔")
        #expect(english.format(.oneThird(ofHundred: .yards), in: .yards).text == "33⅓")
        #expect(english.format(Distance(ticks: 100_000), in: .metres, signed: true).text == "+⅓")
    }

    @Test("Rounded values carry ≈, and a rounded nonzero value is never shown as exact zero")
    func approximate() throws {
        let fiftyMetresInYards = english.format(try .whole(50, .metres), in: .yards)
        #expect(fiftyMetresInYards == FormattedDistance(text: "≈\u{00A0}54.68", isApproximate: true))
        let tiny = english.format(Distance(ticks: 1), in: .metres, signed: true)
        #expect(tiny.isApproximate)
        #expect(tiny.text == "+<\u{00A0}0.01")
        #expect(english.format(Distance(ticks: -44), in: .metres, signed: true).text == "\u{2212}<\u{00A0}0.01")
    }

    @Test("Signed deltas use + and the true minus sign")
    func signed() throws {
        #expect(english.format(try .whole(-80, .metres), in: .metres, signed: true).text == "\u{2212}80")
        #expect(english.format(try .whole(40, .metres), in: .metres, signed: true).text == "+40")
        #expect(english.format(.zero, in: .metres, signed: true).text == "0")
        #expect(english.format(Distance(ticks: -750_000), in: .metres, signed: true).text == "\u{2212}2.5")
    }

    @Test("Exact values round-trip through the parser", arguments: ["en_US", "de_DE", "fr_FR"])
    func roundTrip(identifier: String) throws {
        let locale = Locale(identifier: identifier)
        let formatter = DistanceFormatter(locale: locale)
        let parser = NumberInputParser(locale: locale)
        var random = SplitMix64(seed: 7)
        for _ in 0..<500 {
            let unit: LengthUnit = random.next(below: 2) == 0 ? .metres : .yards
            let hundredths = Int64(random.next(below: 1_000_000))
            let ticks = unit == .metres ? hundredths * 3_000 : (hundredths / 5) * 13_716
            let formatted = formatter.format(Distance(ticks: ticks), in: unit)
            #expect(!formatted.isApproximate)
            #expect(try parser.distance(from: formatted.text, unit: unit).ticks == ticks, "\(formatted.text)")
        }
        #expect(
            try parser.distance(from: formatter.format(.oneThird(ofHundred: .metres), in: .metres).text, unit: .metres)
                == .oneThird(ofHundred: .metres))
    }
}
