extension Character {
    /// A decimal digit in any script (0–9, ٠–٩, …), not other numerals such as "⅓" or "Ⅳ".
    var isDecimalDigit: Bool {
        unicodeScalars.count == 1 && unicodeScalars.first?.properties.numericType == .decimal
    }
}
