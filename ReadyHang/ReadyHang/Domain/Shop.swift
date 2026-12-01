import Foundation

enum ShopKind: String, Codable, CaseIterable, Identifiable {
    case cleaner
    case tailor
    case both

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cleaner: "Cleaner"
        case .tailor: "Tailor"
        case .both: "Cleaner & Tailor"
        }
    }

    var symbol: String {
        switch self {
        case .cleaner: "bubbles.and.sparkles"
        case .tailor: "scissors"
        case .both: "sparkles"
        }
    }
}

struct Shop: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var kind: ShopKind = .cleaner
    var phone = ""
    var address = ""
    var note = ""
    var stamp = ""
    var promisedDays = 3
    var holdDays = 30
    var feePerDay: Double?
    var isArchived = false
    var createdAt = Date()
}
