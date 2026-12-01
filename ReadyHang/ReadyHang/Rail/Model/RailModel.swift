import Foundation

enum RailFilter: String, CaseIterable, Identifiable {
    case all
    case inWork
    case ready
    case storage

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .inWork: "In work"
        case .ready: "Ready"
        case .storage: "Storage"
        }
    }

    var status: DropStatus? {
        switch self {
        case .all: nil
        case .inWork: .inWork
        case .ready: .ready
        case .storage: .storage
        }
    }
}

enum RailSort: String, CaseIterable, Identifiable {
    case pickup
    case dropped
    case fee

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pickup: "Pickup day"
        case .dropped: "Drop day"
        case .fee: "Fee risk"
        }
    }
}

struct RailShopBulb: Identifiable, Hashable {
    let id: UUID
    let name: String
    let count: Int
}

struct RailBundle: Identifiable, Hashable {
    let id: UUID
    let shopName: String
    let dropIDs: [UUID]
    let pieces: String
}
