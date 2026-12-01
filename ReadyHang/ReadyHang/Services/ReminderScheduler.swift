import Foundation
import UserNotifications

final class ReminderScheduler {
    static let shared = ReminderScheduler()

    private let center = UNUserNotificationCenter.current()

    func requestAccess() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func refresh(store: DataStore) {
        let settings = store.settings
        var requests: [UNNotificationRequest] = []
        let now = Date()

        for drop in store.activeDrops where drop.remind {
            let pieceName = store.piece(drop.pieceID)?.name ?? "Your piece"
            let shopName = store.shop(drop.shopID)?.name ?? "the shop"
            if let date = fireDate(drop.readyOn, hour: settings.remindHour), date > now {
                requests.append(request(
                    id: "ready-\(drop.id.uuidString)",
                    title: "\(pieceName) is ready",
                    body: "Pick it up at \(shopName) any time from today.",
                    date: date,
                    tone: settings.tone(for: .ready)
                ))
            }
            let hold = store.holdUntil(drop)
            if let date = fireDate(hold, hour: settings.remindHour), date > now {
                requests.append(request(
                    id: "storage-\(drop.id.uuidString)",
                    title: "Last free day for \(pieceName)",
                    body: "\(shopName) starts charging for storage tomorrow.",
                    date: date,
                    tone: settings.tone(for: .storage)
                ))
            }
        }

        for reminder in store.reminders where !reminder.isDone {
            if let date = fireDate(reminder.day, hour: settings.remindHour), date > now {
                requests.append(request(
                    id: "note-\(reminder.id.uuidString)",
                    title: "ReadyHang",
                    body: reminder.text,
                    date: date,
                    tone: settings.tone(for: .ready)
                ))
            }
        }

        let upcoming = requests.sorted { first, second in
            let a = (first.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() ?? .distantFuture
            let b = (second.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() ?? .distantFuture
            return a < b
        }.prefix(60)

        let soundsOn = settings.soundsOn
        center.removeAllPendingNotificationRequests()
        for item in upcoming {
            if !soundsOn {
                let content = (item.content.mutableCopy() as? UNMutableNotificationContent) ?? UNMutableNotificationContent()
                content.sound = nil
                center.add(UNNotificationRequest(identifier: item.identifier, content: content, trigger: item.trigger))
            } else {
                center.add(item)
            }
        }
    }

    private func fireDate(_ day: Date, hour: Int) -> Date? {
        Calendar.app.date(bySettingHour: hour, minute: 0, second: 0, of: day.dayStart)
    }

    private func request(id: String, title: String, body: String, date: Date, tone: SoundTone) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = UNNotificationSound(named: UNNotificationSoundName(tone.notificationFile))
        let parts = Calendar.app.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }
}
