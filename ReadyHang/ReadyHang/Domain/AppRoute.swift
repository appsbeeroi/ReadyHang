import Foundation

enum AppRoute: Hashable {
    case ticket(UUID)
    case bundle(UUID)
    case shop(UUID)
    case piece(UUID)
    case privacy
}

enum DropFormRoute: Identifiable, Hashable {
    case new(shopID: UUID?)
    case edit(UUID)
    case again(pieceID: UUID, shopID: UUID?)

    var id: String {
        switch self {
        case .new(let shopID): "new-\(shopID?.uuidString ?? "")"
        case .edit(let id): "edit-\(id.uuidString)"
        case .again(let pieceID, _): "again-\(pieceID.uuidString)"
        }
    }
}

struct DayRef: Identifiable, Hashable {
    let day: Date

    var id: Date { day }
}

struct IDRef: Identifiable, Hashable {
    let id: UUID
}
