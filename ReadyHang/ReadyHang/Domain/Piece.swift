import Foundation

enum Season: String, Codable, CaseIterable, Identifiable {
    case winter
    case spring
    case summer
    case autumn
    case festive

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }

    var symbol: String {
        switch self {
        case .winter: "snowflake"
        case .spring: "leaf"
        case .summer: "sun.max"
        case .autumn: "wind"
        case .festive: "sparkles"
        }
    }
}

struct PieceNote: Codable, Identifiable, Hashable {
    var id = UUID()
    var date = Date()
    var text: String
}

struct Piece: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var kindID: UUID?
    var season: Season?
    var isRetired = false
    var notes: [PieceNote] = []
}
