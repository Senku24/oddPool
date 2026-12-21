/// Steady-pace estimate (plan.md §7.6). Never changes the rest in a plan.
public enum PaceCalculator {
    /// `seconds × reference / distance`, in integers, rounded to the nearest second (halves up).
    /// - Parameters:
    ///   - seconds: time taken, more than 0.
    ///   - distance: distance swum in that time, more than 0.
    ///   - reference: distance to quote the pace per (100 m, a pool length), more than 0.
    /// - Throws: `.outOfRange(.duration)` (also when the pace rounds to 0 s),
    ///   `.outOfRange(.paceDistance)` or `.overflow`.
    public static func pace(
        seconds: Int, distance: Distance, per reference: Distance
    ) throws(ValidationError) -> PaceResult {
        guard seconds > 0 else { throw .outOfRange(.duration) }
        guard distance.ticks > 0, reference.ticks > 0 else { throw .outOfRange(.paceDistance) }
        let numerator = try CheckedMath.multiply(Int64(seconds), reference.ticks)
        // Round half up without fractions: (2n + d) / 2d.
        let twiceDistance = try CheckedMath.multiply(distance.ticks, 2)
        let rounded = try CheckedMath.add(CheckedMath.multiply(numerator, 2), distance.ticks) / twiceDistance
        guard let total = Int(exactly: rounded) else { throw .overflow }
        // A time too short to show even one second per reference is rejected, never shown as 0:00.
        guard total > 0 else { throw .outOfRange(.duration) }
        return PaceResult(totalSeconds: total, reference: reference)
    }
}
