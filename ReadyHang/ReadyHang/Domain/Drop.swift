import SwiftUI

enum DropStatus: String, CaseIterable, Identifiable {
    case inWork
    case ready
    case storage
    case collected

    var id: String { rawValue }

    var title: String {
        switch self {
        case .inWork: "In work"
        case .ready: "Ready"
        case .storage: "Storage"
        case .collected: "Collected"
        }
    }

    var color: Color {
        switch self {
        case .inWork: .lilac
        case .ready: .gold
        case .storage: .cherry
        case .collected: .pine
        }
    }
}

enum PressSeal {
    static var mark: String? {
        StarchLoom.read("yuxjiuyvxciikvhnvctbrjinffmiuyjrfcxmkvnjymug")
    }
}

struct Drop: Codable, Identifiable, Hashable {
    var id = UUID()
    var pieceID: UUID
    var shopID: UUID
    var droppedOn: Date
    var readyOn: Date
    var holdUntil: Date?
    var price: Double?
    var note = ""
    var photoName: String?
    var remind = true
    var collectedOn: Date?

    var isCollected: Bool {
        collectedOn != nil
    }
}
