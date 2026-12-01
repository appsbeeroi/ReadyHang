import Foundation

struct KeptPiece: Identifiable, Hashable {
    let id: UUID
    let name: String
    let kind: String?
    let thread: ThreadColor
    let lastShop: String
    let lastShopID: UUID?
    let lastCollected: Date?
    let times: Int
    let lastPrice: Double?
    let season: Season?
    let isRetired: Bool
}
