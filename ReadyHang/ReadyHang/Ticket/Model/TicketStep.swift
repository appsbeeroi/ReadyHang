import SwiftUI

struct TicketStep: Identifiable {
    let id: Int
    let title: String
    let date: Date?
    let detail: String
    let color: Color
    let isDone: Bool
}
