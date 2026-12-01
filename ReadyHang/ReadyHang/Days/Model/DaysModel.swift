import Foundation

struct DayLine: Identifiable, Hashable {
    let id: UUID
    let piece: String
    let shop: String
    let thread: ThreadColor
    let status: DropStatus
}

struct PickupGroup: Identifiable, Hashable {
    let id: Date
    let lines: [DayLine]
}
