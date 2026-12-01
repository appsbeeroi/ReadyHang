import SwiftUI
import Combine

final class ReminderFormViewModel: ObservableObject {
    @Published var text = ""
    @Published var day = Date().dayStart
    @Published var dialog: DialogConfig?
    @Published private(set) var shouldClose = false

    let ideas = ["Ask about the lining", "Bring the belt", "Pay the deposit", "Check the hem length", "Pick up the hangers"]

    private let store: DataStore
    private var editing: DayReminder?

    init(route: ReminderRoute, store: DataStore = .shared) {
        self.store = store
        switch route {
        case .new(let date):
            day = date.dayStart
        case .edit(let id):
            if let reminder = store.reminders.first(where: { $0.id == id }) {
                editing = reminder
                text = reminder.text
                day = reminder.day
            }
        }
    }

    var title: String {
        editing == nil ? "New reminder" : "Edit reminder"
    }

    var isEditing: Bool {
        editing != nil
    }

    var canSave: Bool {
        !text.trimmed.isEmpty
    }

    var hint: String {
        let hour = store.settings.remindHour
        let ring = Calendar.app.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
        if ring <= Date() {
            return "\(hour):00 has passed today, so it stays as a quiet note on the calendar"
        }
        return "You will hear it at \(hour):00 on \(day.shortDay)"
    }

    func useIdea(_ idea: String) {
        HapticService.select()
        text = idea
    }

    func save() {
        guard canSave else { return }
        var reminder = editing ?? DayReminder(day: day, text: text)
        reminder.text = text.trimmed
        reminder.day = day.dayStart
        store.saveReminder(reminder)
        SoundService.shared.play(.ribbonPop)
        HapticService.success()
        shouldClose = true
    }

    func askDelete() {
        guard let editing else { return }
        dialog = DialogConfig(
            art: .elementSnowflake,
            title: "Remove this reminder?",
            message: "“\(editing.text)” will disappear from \(editing.day.shortDay).",
            tone: .danger,
            confirmTitle: "Remove",
            cancelTitle: "Keep it"
        ) { [weak self] in
            self?.store.deleteReminder(editing.id)
            SoundService.shared.play(.ticketTear)
            self?.shouldClose = true
        }
    }
}
