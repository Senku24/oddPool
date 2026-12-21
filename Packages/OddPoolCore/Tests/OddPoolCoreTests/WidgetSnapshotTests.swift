import Foundation
import Testing

@testable import OddPoolCore

@Suite("Widget snapshot (P3-07)")
struct WidgetSnapshotTests {
    private let demoPool: Pool

    init() throws { demoPool = try Pool(length: .whole(20, .metres), unit: .metres) }

    func demoSnapshot() throws -> WidgetSnapshot {
        let pool = demoPool
        let rows = try [(1, 200), (8, 50), (4, 100), (4, 25), (1, 100)].map { reps, metres in
            try SourceSet(reps: reps, distancePerRep: .whole(Int64(metres), .metres), unit: .metres, restSeconds: 0)
        }
        let summary = try ConversionEngine.convert(
            Workout(rows: rows), in: pool,
            options: ConversionOptions(strategy: .matchDistance, returnAfterEachRep: false))
        return WidgetSnapshot(
            planId: UUID(uuidString: "6F0E1D2C-3B4A-4958-8776-655443322110") ?? UUID(),
            summary: summary, pool: pool, formatter: DistanceFormatter(locale: Locale(identifier: "en_US")),
            unitLabel: { $0 == .metres ? "m" : "yd" },
            generatedAt: Date(timeIntervalSince1970: 1_798_000_000))
    }

    @Test("Built from a plan: planned totals only, no names")
    func fromPlan() throws {
        let snapshot = try demoSnapshot()
        #expect(snapshot.schemaVersion == 1)
        #expect(snapshot.poolDisplay == "20\u{00A0}m")
        #expect(snapshot.totalLengths == 60)
        #expect(snapshot.totalDistanceDisplay == "1,200\u{00A0}m")
        #expect(snapshot.finishWall == .start)
        #expect(snapshot.totalDistance == (try Distance.whole(1_200, .metres)))
    }

    @Test("JSON round-trips with the plan.md §8.2 keys")
    func codable() throws {
        let snapshot = try demoSnapshot()
        let data = try snapshot.encoded()
        let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        for key in [
            "schemaVersion", "planId", "poolDisplay", "totalLengths", "totalDistanceDisplay", "finishWall",
            "generatedAt",
        ] {
            #expect(object[key] != nil, "\(key)")
        }
        #expect(try WidgetSnapshot.decode(from: data) == snapshot)
    }

    @Test("Content equality ignores only the time it was written")
    func sameContent() throws {
        let snapshot = try demoSnapshot()
        func copy(lengths: Int, at time: TimeInterval) -> WidgetSnapshot {
            WidgetSnapshot(
                planId: snapshot.planId, totalLengths: lengths, totalDistance: snapshot.totalDistance,
                finishWall: snapshot.finishWall, pool: demoPool,
                formatter: DistanceFormatter(locale: Locale(identifier: "en_US")),
                unitLabel: { $0 == .metres ? "m" : "yd" }, generatedAt: Date(timeIntervalSince1970: time))
        }
        #expect(copy(lengths: 60, at: 1).hasSameContent(as: snapshot))
        #expect(!copy(lengths: 61, at: 1).hasSameContent(as: snapshot))
    }

    @Test("A snapshot from a newer app version is refused, not misread")
    func newerSchema() throws {
        var object = try #require(
            try JSONSerialization.jsonObject(with: try demoSnapshot().encoded()) as? [String: Any])
        object["schemaVersion"] = 2
        let data = try JSONSerialization.data(withJSONObject: object)
        #expect(throws: WidgetSnapshot.DecodeError.unsupportedSchemaVersion(2)) {
            try WidgetSnapshot.decode(from: data)
        }
    }
}
