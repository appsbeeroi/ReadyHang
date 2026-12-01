import SwiftUI

enum ThreadColor: String, Codable, CaseIterable, Identifiable {
    case berry
    case grape
    case gold
    case frost
    case lilac
    case cherry
    case pine
    case cream

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .berry: .berry
        case .grape: .grape
        case .gold: .gold
        case .frost: .frost
        case .lilac: .lilac
        case .cherry: .cherry
        case .pine: .pine
        case .cream: .cream
        }
    }

    var title: String {
        rawValue.capitalized
    }
}

struct GarmentKind: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var thread: ThreadColor
    var order: Int
    var isHidden = false

    static var starters: [GarmentKind] {
        [
            GarmentKind(name: "Coat", thread: .berry, order: 0),
            GarmentKind(name: "Suit", thread: .grape, order: 1),
            GarmentKind(name: "Dress", thread: .frost, order: 2),
            GarmentKind(name: "Shirt", thread: .cream, order: 3),
            GarmentKind(name: "Knitwear", thread: .gold, order: 4),
            GarmentKind(name: "Trousers", thread: .lilac, order: 5)
        ]
    }
}
