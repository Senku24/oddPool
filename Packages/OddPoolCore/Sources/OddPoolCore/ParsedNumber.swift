/// A non-negative number exactly as typed: `mantissa / 10^scale`, plus `thirds` / 3.
struct ParsedNumber {
    /// The digits as one integer, e.g. 175 for "17.5".
    let mantissa: Int64
    /// Digits after the decimal separator, 0–2.
    let scale: Int
    /// 0, or 1 / 2 for a trailing "⅓" / "⅔" (only with `scale` 0).
    let thirds: Int

    /// Exact ticks in `unit`.
    /// - Throws: `.notExactInYards` when the value is not whole ticks, or `.overflow`.

    func ticks(in unit: LengthUnit) throws(ValidationError) -> Int64 {
        if thirds > 0 {
            // (n + t/3) units = (3n + t) × ticksPerUnit / 3; ticksPerUnit is divisible by 3.
            let total = try CheckedMath.add(CheckedMath.multiply(mantissa, 3), Int64(thirds))
            return try CheckedMath.multiply(total, unit.ticksPerUnit / 3)
        }
        var divisor: Int64 = 1
        for _ in 0..<scale { divisor = try CheckedMath.multiply(divisor, 10) }
        let scaled = try CheckedMath.multiply(mantissa, unit.ticksPerUnit)
        guard scaled % divisor == 0 else { throw .notExactInYards }
        return scaled / divisor
    }
}
