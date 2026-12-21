import Foundation
import OddPoolCore

/// A custom pool's typed length. Accepts the locale's decimals and ⅓ (app.md §04 Pools).
struct CustomPoolDraft: Equatable {
    var lengthText = ""
    var unit = LengthUnit.metres

    /// 33⅓ m, exactly a third of 100 m.
    static let thirdText = "33⅓"

    func pool(locale: Locale) -> Result<Pool, CustomPoolError> {
        do {
            let length = try NumberInputParser(locale: locale).distance(from: lengthText, unit: unit)
            return .success(try Pool(length: length, unit: unit))
        } catch {
            switch error {
            case .notANumber, .empty, .tooManyDecimals: return .failure(.number)
            case .notExactInYards: return .failure(.yardsExact)
            default: return .failure(unit == .yards ? .rangeYards : .range)
            }
        }
    }

    /// The three easily confused pools, when the typed length is one of them.
    func lookalikes(locale: Locale) -> [Lookalike] {
        let hundredths: [Int64] = [3_300, 3_330]
        let lengths =
            hundredths.map { Distance(ticks: $0 * LengthUnit.metres.ticksPerUnit / 100) }
            + [.oneThird(ofHundred: .metres)]
        guard unit == .metres, case .success(let typed) = pool(locale: locale),
            lengths.contains(typed.length),
            let hundred = try? SourceSet(
                reps: 1, distancePerRep: .whole(100, .metres), unit: .metres, restSeconds: 0)
        else { return [] }
        return lengths.compactMap { length in
            guard let pool = try? Pool(length: length, unit: .metres),
                let converted = try? ConversionEngine.convert(
                    hundred, in: pool, options: ConversionOptions(strategy: .keepReps, returnAfterEachRep: false))
            else { return nil }
            return Lookalike(
                length: length, lengths: converted.totalLengths, actual: converted.actualDistance,
                isTyped: length == typed.length)
        }
    }

    /// What 100 m becomes in one of the similar pools.
    struct Lookalike: Equatable {
        let length: Distance
        let lengths: Int
        let actual: Distance
        let isTyped: Bool
    }
}

/// Why a typed pool length is not accepted.
enum CustomPoolError: Error, Equatable {
    case number, range, rangeYards, yardsExact

    var message: String {
        switch self {
        case .number: String(localized: "error.number")
        case .range: String(localized: "error.pool")
        case .rangeYards: String(localized: "error.pool.yards")
        case .yardsExact: String(localized: "error.yardsExact")
        }
    }
}
