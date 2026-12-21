/// A distance ready to show, with its unit added by the caller.
public struct FormattedDistance: Hashable, Sendable {
    /// The number as text, e.g. "997.5", "33⅓", "≈ 54.68" (with a non-breaking space).
    public let text: String
    /// True when the text is rounded. Never show a rounded value as exact (app.md §05).
    public let isApproximate: Bool
}
