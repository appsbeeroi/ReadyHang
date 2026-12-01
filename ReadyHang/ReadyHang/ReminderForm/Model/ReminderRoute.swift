import Foundation

enum ReminderRoute: Identifiable, Hashable {
    case new(Date)
    case edit(UUID)

    var id: String {
        switch self {
        case .new(let day): "new-\(day.timeIntervalSince1970)"
        case .edit(let id): "edit-\(id.uuidString)"
        }
    }
}
