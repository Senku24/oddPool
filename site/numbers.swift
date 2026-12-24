// Prints every number used on the website as JSON, from the real conversion engine.
// See site/context.md ("Refreshing the numbers") for how to run it.
import Foundation
import OddPoolCore

let formatter = DistanceFormatter(locale: Locale(identifier: "en_GB"))
let nbsp = "\u{00A0}"

func text(_ distance: Distance, _ unit: LengthUnit, signed: Bool = false) -> String {
    formatter.format(distance, in: unit, signed: signed).text + nbsp + unit.rawValue
}

struct NamedPool {
    let key: String
    let pool: Pool
}

func pool(_ key: String, _ length: Distance, _ unit: LengthUnit) throws -> NamedPool {
    NamedPool(key: key, pool: try Pool(length: length, unit: unit))
}

/// "17.5 m" is 1750 hundredths; `ticksPerUnit` divides by 100 exactly for metres.
func metres(hundredths: Int64) -> Distance { Distance(ticks: hundredths * 3_000) }

let pools = [
    try pool("17.5m", metres(hundredths: 1_750), .metres),
    try pool("20m", .whole(20, .metres), .metres),
    try pool("25m", .whole(25, .metres), .metres),
    try pool("33m", .whole(33, .metres), .metres),
    try pool("33.3m", metres(hundredths: 3_330), .metres),
    try pool("33third", .oneThird(ofHundred: .metres), .metres),
    try pool("50m", .whole(50, .metres), .metres),
    try pool("25yd", .whole(25, .yards), .yards),
]

func describe(_ set: ConvertedSet, start: Wall, finish: Wall, unit: LengthUnit) -> [String: Any] {
    var restChange = 0
    for case .aggregateRestChanged(let from, let to) in set.warnings { restChange = to - from }
    return [
        "source": set.source.reps == 1
            ? text(set.source.distancePerRep, set.source.unit)
            : "\(set.source.reps)\(nbsp)×\(nbsp)\(text(set.source.distancePerRep, set.source.unit))",
        "result": "\(set.reps)\(nbsp)×\(nbsp)\(text(set.distancePerRep, unit))",
        "reps": set.reps,
        "lengthsPerRep": set.lengthsPerRep,
        "totalLengths": set.totalLengths,
        "repDistance": text(set.distancePerRep, unit),
        "planned": text(set.originalDistance, set.source.unit),
        "total": text(set.actualDistance, unit),
        "totalInSourceUnit": text(set.actualDistance, set.source.unit),
        "delta": text(set.delta, unit, signed: true),
        "deltaInMetres": text(set.delta, .metres, signed: true),
        "deltaInSourceUnit": text(set.delta, set.source.unit, signed: true),
        "eachDelta": text(Distance(ticks: set.distancePerRep.ticks - set.source.distancePerRep.ticks), set.source.unit, signed: true),
        "exact": set.delta == .zero,
        "restChangeSeconds": restChange,
        "fallback": set.usedFallback,
        "over10Percent": set.warnings.contains(.largeChange),
        "startWall": start == .start ? "Start" : "Far",
        "finishWall": finish == .start ? "Start" : "Far",
    ]
}

func convert(_ reps: Int, _ value: Int64, _ unit: LengthUnit, rest: Int = 0, in named: NamedPool) throws -> [String: Any] {
    let set = try SourceSet(reps: reps, distancePerRep: .whole(value, unit), unit: unit, restSeconds: rest)
    var out: [String: Any] = [:]
    for (key, strategy, back) in [
        ("keep", Strategy.keepReps, false), ("match", .matchDistance, false), ("keepReturn", .keepReps, true),
    ] {
        let result = try ConversionEngine.convert(
            set, in: named.pool, options: ConversionOptions(strategy: strategy, returnAfterEachRep: back))
        out[key] = describe(
            result, start: .start, finish: result.finishWall(startingAt: .start), unit: named.pool.unit)
    }
    return out
}

var sets: [String: Any] = [:]
@MainActor func add(_ reps: Int, _ value: Int64, _ unit: LengthUnit, _ poolKeys: [String]) throws {
    for named in pools where poolKeys.contains(named.key) {
        sets["\(reps)x\(value)\(unit.rawValue)@\(named.key)"] = try convert(reps, value, unit, rest: 15, in: named)
    }
}

// One continuous swim, then sets with 15 s rest. Only what site/pages uses.
for distance: Int64 in [25, 50, 75, 100, 150, 200, 400, 1_500] { try add(1, distance, .metres, ["20m"]) }
for distance: Int64 in [50, 100, 200, 400, 1_000, 1_500] {
    try add(1, distance, .metres, ["33m", "33.3m", "33third"])
}
for distance: Int64 in [500, 750, 1_000, 1_500] {
    try add(1, distance, .metres, ["17.5m", "20m", "25m", "33m", "33third", "50m", "25yd"])
}
try add(1, 1_760, .yards, ["17.5m", "20m", "25m", "33m", "33third", "50m", "25yd"])
for distance: Int64 in [100, 200, 400, 1_500] { try add(1, distance, .metres, ["25yd"]) }
for distance: Int64 in [100, 200, 500, 1_000, 1_650] { try add(1, distance, .yards, ["25m"]) }
for (reps, distance): (Int, Int64) in [(8, 50), (10, 50), (4, 25), (8, 25), (4, 75), (4, 100), (3, 200)] {
    try add(reps, distance, .metres, ["20m"])
}
for (reps, distance): (Int, Int64) in [(8, 50), (4, 25), (8, 25), (4, 100), (10, 100)] {
    try add(reps, distance, .metres, ["33third"])
}
for (reps, distance): (Int, Int64) in [(10, 50), (4, 100), (10, 100), (3, 200)] {
    try add(reps, distance, .yards, ["25m"])
}

// The pool picker on the home page.
try add(8, 50, .metres, ["17.5m", "25m", "25yd", "50m"])

let sampleRows: [(String, Int, Int64, Int)] = [
    ("Warm-up", 1, 200, 0), ("Free", 8, 50, 15), ("Back", 4, 100, 20), ("Sprint", 4, 25, 30), ("Easy", 1, 100, 0),
]
let workout = try Workout(rows: sampleRows.map {
    try SourceSet(reps: $0.1, distancePerRep: .whole($0.2, .metres), unit: .metres, restSeconds: $0.3)
})
let twenty = pools[1].pool
let plan = try ConversionEngine.convert(
    workout, in: twenty, options: ConversionOptions(strategy: .matchDistance, returnAfterEachRep: false))
let sample: [String: Any] = [
    "rows": zip(sampleRows, plan.rows).map { row, converted -> [String: Any] in
        var item = describe(converted.converted, start: converted.startWall, finish: converted.finishWall, unit: .metres)
        item["label"] = row.0
        return item
    },
    "planned": text(plan.originalDistance, .metres), "total": text(plan.actualDistance, .metres),
    "totalLengths": plan.totalLengths, "finishWall": plan.finishWall == .start ? "Start" : "Far",
]

let poolSizes = Dictionary(uniqueKeysWithValues: pools.map {
    ($0.key, ["own": text($0.pool.length, $0.pool.unit), "m": text($0.pool.length, .metres), "yd": text($0.pool.length, .yards)])
})
let json = try JSONSerialization.data(
    withJSONObject: ["pools": poolSizes, "sets": sets, "sample": sample], options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
print(String(decoding: json, as: UTF8.self))
