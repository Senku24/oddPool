/// Flip's five poses (design.md §7). Puzzled is only for empty and warning states.
enum FlipPose: CaseIterable, Sendable {
    case idle, pushOff, turn, landing, puzzled

    var art: FlipArt {
        switch self {
        case .idle: .idle
        case .pushOff: .pushOff
        case .turn: .turn
        case .landing: .landing
        case .puzzled: .puzzled
        }
    }
}
