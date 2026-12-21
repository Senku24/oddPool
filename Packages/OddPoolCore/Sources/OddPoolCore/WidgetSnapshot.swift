import Foundation

/// What the widget shows for the pinned plan (plan.md §8.2 `widget-snapshot.json`).
///
/// Planned totals only, never live progress, and never a plan or pool name (app.md §07).
/// The app is the only writer; the widget only reads it.
public struct WidgetSnapshot: Hashable, Codable, Sendable {
    /// Why a stored snapshot could not be read.
    public enum DecodeError: Error, Equatable, Sendable {
        /// Written by a newer app version; show the empty state rather than misread it.
        case unsupportedSchemaVersion(Int)
    }

    /// The schema this build writes and reads.
    public static let currentSchemaVersion = 1

    /// The schema the snapshot was written with; see `currentSchemaVersion`.
    public let schemaVersion: Int
    /// The pinned plan, for `oddpool://deck/<uuid>` and `oddpool://summary/<uuid>`.
    public let planId: UUID
    /// Pool length, exact, for VoiceOver labels with expanded units.
    public let poolLength: Distance
    /// The unit the pool is labelled in.
    public let poolUnit: LengthUnit
    /// Pool length as shown, e.g. "20 m" (non-breaking space).
    public let poolDisplay: String
    /// Lengths in the whole plan.
    public let totalLengths: Int
    /// Distance actually swum, exact.
    public let totalDistance: Distance
    /// Distance as shown, e.g. "1,200 m".
    public let totalDistanceDisplay: String
    /// The wall the plan ends at.
    public let finishWall: Wall
    /// When the app wrote this snapshot.
    public let generatedAt: Date

    /// Builds the snapshot for a pinned plan. Display text uses the pool's unit.
    /// - Parameter unitLabel: the localized short unit ("m", "yd") from the app's String Catalog.
    public init(
        planId: UUID, summary: PlanSummary, pool: Pool, formatter: DistanceFormatter,
        unitLabel: (LengthUnit) -> String = { $0.rawValue }, generatedAt: Date
    ) {
        self.init(
            planId: planId, totalLengths: summary.totalLengths, totalDistance: summary.actualDistance,
            finishWall: summary.finishWall, pool: pool, formatter: formatter, unitLabel: unitLabel,
            generatedAt: generatedAt)
    }

    /// Builds the snapshot from totals already confirmed in a saved plan.
    /// - Parameter unitLabel: the localized short unit ("m", "yd") from the app's String Catalog.
    public init(
        planId: UUID, totalLengths: Int, totalDistance: Distance, finishWall: Wall, pool: Pool,
        formatter: DistanceFormatter, unitLabel: (LengthUnit) -> String = { $0.rawValue }, generatedAt: Date
    ) {
        schemaVersion = Self.currentSchemaVersion
        self.planId = planId
        poolLength = pool.length
        poolUnit = pool.unit
        poolDisplay = Self.withUnit(formatter.format(pool.length, in: pool.unit), unitLabel(pool.unit))
        self.totalLengths = totalLengths
        self.totalDistance = totalDistance
        totalDistanceDisplay = Self.withUnit(
            formatter.format(totalDistance, in: pool.unit), unitLabel(pool.unit))
        self.finishWall = finishWall
        self.generatedAt = generatedAt
    }

    /// True when both would show the same widget; only `generatedAt` may differ.
    public func hasSameContent(as other: WidgetSnapshot) -> Bool {
        schemaVersion == other.schemaVersion && planId == other.planId && poolLength == other.poolLength
            && poolUnit == other.poolUnit && poolDisplay == other.poolDisplay && totalLengths == other.totalLengths
            && totalDistance == other.totalDistance && totalDistanceDisplay == other.totalDistanceDisplay
            && finishWall == other.finishWall
    }

    /// JSON with ISO-8601 dates and sorted keys, for an atomic write to the App Group.
    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    /// Reads a stored snapshot.
    /// - Throws: `DecodeError.unsupportedSchemaVersion` for any schema other than the current one
    ///   (the app rewrites the snapshot on launch), or a `DecodingError`.
    public static func decode(from data: Data) throws -> WidgetSnapshot {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let version = try decoder.decode(VersionProbe.self, from: data).schemaVersion
        guard version == currentSchemaVersion else { throw DecodeError.unsupportedSchemaVersion(version) }
        return try decoder.decode(WidgetSnapshot.self, from: data)
    }

    private static func withUnit(_ formatted: FormattedDistance, _ unit: String) -> String {
        formatted.text + "\u{00A0}" + unit
    }

    private struct VersionProbe: Decodable {
        let schemaVersion: Int
    }
}
