/// Settings that apply to every row of a conversion.
public struct ConversionOptions: Hashable, Codable, Sendable {
    /// The workout's strategy; a row's `SourceSet.strategyOverride` wins over it.
    public let strategy: Strategy
    /// When on, every rep ends back at the wall it started from (even lengths per rep).
    public let returnAfterEachRep: Bool

    /// Creates options for converting every row of a workout.
    public init(strategy: Strategy, returnAfterEachRep: Bool) {
        self.strategy = strategy
        self.returnAfterEachRep = returnAfterEachRep
    }
}
