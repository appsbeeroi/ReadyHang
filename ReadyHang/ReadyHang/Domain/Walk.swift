import Foundation

struct Walk: Codable, Identifiable, Hashable {
    var id = UUID()
    var day: Date
    var shopOrder: [UUID] = []
    var dropIDs: [UUID] = []
    var checkedIDs: Set<UUID> = []
    var closedOn: Date?

    var isClosed: Bool {
        closedOn != nil
    }
}

struct DayReminder: Codable, Identifiable, Hashable {
    var id = UUID()
    var day: Date
    var text: String
    var isDone = false
}
