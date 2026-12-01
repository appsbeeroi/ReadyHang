import Foundation

enum ShopSort: String, CaseIterable, Identifiable {
    case onRail
    case nextPickup
    case recent
    case name

    var id: String { rawValue }

    var title: String {
        switch self {
        case .onRail: "Most on rail"
        case .nextPickup: "Next pickup"
        case .recent: "Recent"
        case .name: "A to Z"
        }
    }
}

struct ShopCard: Identifiable, Hashable {
    let id: UUID
    let name: String
    let kind: ShopKind
    let stamp: String
    let onRail: Int
    let ready: Int
    let nextPickup: Date?
    let lastDrop: Date?
    let isArchived: Bool
}
