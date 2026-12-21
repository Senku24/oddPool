/// Overflow-checked integer arithmetic for distance math. Never traps, never wraps.
enum CheckedMath {
    /// `lhs + rhs`, or `.overflow`.
    static func add(_ lhs: Int64, _ rhs: Int64) throws(ValidationError) -> Int64 {
        let (value, overflow) = lhs.addingReportingOverflow(rhs)
        guard !overflow else { throw .overflow }
        return value
    }

    /// `lhs − rhs`, or `.overflow`.
    static func subtract(_ lhs: Int64, _ rhs: Int64) throws(ValidationError) -> Int64 {
        let (value, overflow) = lhs.subtractingReportingOverflow(rhs)
        guard !overflow else { throw .overflow }
        return value
    }

    /// `lhs × rhs`, or `.overflow`.
    static func multiply(_ lhs: Int64, _ rhs: Int64) throws(ValidationError) -> Int64 {
        let (value, overflow) = lhs.multipliedReportingOverflow(by: rhs)
        guard !overflow else { throw .overflow }
        return value
    }

    /// `|value|`, or `.overflow` for `Int64.min`.
    static func magnitude(_ value: Int64) throws(ValidationError) -> Int64 {
        guard value != .min else { throw .overflow }
        return value < 0 ? -value : value
    }
}
