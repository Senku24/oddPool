/// The sheets Convert can show, one at a time.
enum ConvertSheet: Identifiable {
    case pools
    case quickSet
    case newSet
    case row(WorkoutRow)

    var id: String {
        switch self {
        case .pools: "pools"
        case .quickSet: "quickSet"
        case .newSet: "newSet"
        case .row(let row): row.id.uuidString
        }
    }
}
