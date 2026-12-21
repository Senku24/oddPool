import OddPoolCore

/// Wall names in words (strings.md §2): never colour alone.
enum WallText {
    /// "Start" or "Far".
    static func name(_ wall: Wall) -> String {
        switch wall {
        case .start: String(localized: "wall.start")
        case .far: String(localized: "wall.far")
        }
    }

    /// For VoiceOver: "the start wall" / "the far wall".
    static func spoken(_ wall: Wall) -> String {
        switch wall {
        case .start: String(localized: "wall.start.spoken")
        case .far: String(localized: "wall.far.spoken")
        }
    }
}
