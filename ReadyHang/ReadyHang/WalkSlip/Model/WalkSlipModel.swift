import Foundation

struct WalkStop: Identifiable {
    let id: UUID
    let name: String
    let stamp: String
    let items: [WalkItem]
}

struct WalkItem: Identifiable {
    let id: UUID
    let piece: String
    let thread: ThreadColor
    let price: Double?
    let fee: Double?
    let photoName: String?
}
