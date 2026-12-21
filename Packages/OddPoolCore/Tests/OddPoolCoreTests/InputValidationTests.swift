import Foundation
import Testing

@testable import OddPoolCore

@Suite("Validation bounds (P3-03)")
struct InputValidationTests {
    @Test("Pool length is 5–100 m equivalent")
    func poolBounds() throws {
        #expect(try Pool(length: Distance.whole(5, .metres), unit: .metres).length.ticks == 1_500_000)
        #expect(try Pool(length: Distance.whole(100, .metres), unit: .metres).length.ticks == 30_000_000)
        #expect(try Pool(length: Distance.whole(25, .yards), unit: .yards).unit == .yards)
        #expect(throws: ValidationError.outOfRange(.poolLength)) {
            try Pool(length: Distance(ticks: 1_499_999), unit: .metres)
        }
        #expect(throws: ValidationError.outOfRange(.poolLength)) {
            try Pool(length: Distance(ticks: 30_000_001), unit: .metres)
        }
        // 110 yd is 100.584 m: over the bound even though the unit is yards.
        #expect(throws: ValidationError.outOfRange(.poolLength)) {
            try Pool(length: Distance.whole(110, .yards), unit: .yards)
        }
    }

    @Test("A set checks reps, distance per rep and rest")
    func setBounds() throws {
        let fifty = try Distance.whole(50, .metres)
        let set = try SourceSet(reps: 8, distancePerRep: fifty, unit: .metres, restSeconds: 15)
        #expect(set.totalDistance == (try Distance.whole(400, .metres)))
        #expect(throws: ValidationError.outOfRange(.reps)) {
            try SourceSet(reps: 0, distancePerRep: fifty, unit: .metres, restSeconds: 0)
        }
        #expect(throws: ValidationError.outOfRange(.reps)) {
            try SourceSet(reps: 201, distancePerRep: fifty, unit: .metres, restSeconds: 0)
        }
        #expect(throws: ValidationError.outOfRange(.distancePerRep)) {
            try SourceSet(reps: 1, distancePerRep: Distance(ticks: 299_999), unit: .metres, restSeconds: 0)
        }
        #expect(throws: ValidationError.outOfRange(.distancePerRep)) {
            try SourceSet(reps: 1, distancePerRep: Distance.whole(10_001, .metres), unit: .metres, restSeconds: 0)
        }
        #expect(throws: ValidationError.outOfRange(.rest)) {
            try SourceSet(reps: 1, distancePerRep: fifty, unit: .metres, restSeconds: -1)
        }
        #expect(throws: ValidationError.outOfRange(.rest)) {
            try SourceSet(reps: 1, distancePerRep: fifty, unit: .metres, restSeconds: 601)
        }
        #expect(
            try SourceSet(reps: 200, distancePerRep: Distance.whole(10_000, .metres), unit: .metres, restSeconds: 600)
                .reps == 200)
    }

    @Test("A stored set uses the plan.md §8.2 keys and is validated on decode")
    func setCoding() throws {
        let set = try SourceSet(reps: 8, distancePerRep: .whole(50, .metres), unit: .metres, restSeconds: 15)
        let object = try #require(
            try JSONSerialization.jsonObject(with: JSONEncoder().encode(set)) as? [String: Any])
        #expect(Set(object.keys) == ["reps", "distance", "unit", "restSeconds"])
        #expect(try JSONDecoder().decode(SourceSet.self, from: JSONEncoder().encode(set)) == set)
        let tooMany = Data(#"{"reps":201,"distance":{"ticks":15000000},"unit":"m","restSeconds":0}"#.utf8)
        #expect(throws: ValidationError.outOfRange(.reps)) { try JSONDecoder().decode(SourceSet.self, from: tooMany) }
    }

    @Test("A workout has 1–50 rows")
    func rowBounds() throws {
        let set = try SourceSet(reps: 1, distancePerRep: Distance.whole(100, .metres), unit: .metres, restSeconds: 0)
        #expect(try Workout(rows: [set]).rows.count == 1)
        #expect(try Workout(rows: Array(repeating: set, count: 50)).rows.count == 50)
        #expect(throws: ValidationError.outOfRange(.rows)) { try Workout(rows: []) }
        #expect(throws: ValidationError.outOfRange(.rows)) { try Workout(rows: Array(repeating: set, count: 51)) }
    }

    @Test("Bounds are published for inline error copy")
    func publishedBounds() {
        #expect(InputLimits.reps == 1...200)
        #expect(InputLimits.rows == 1...50)
        #expect(InputLimits.restSeconds == 0...600)
        #expect(InputLimits.poolLengthTicks == 1_500_000...30_000_000)
        #expect(InputLimits.distancePerRepTicks == 300_000...3_000_000_000)
    }
}
