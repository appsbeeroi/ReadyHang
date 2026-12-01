import Foundation

struct AppSettings: Codable, Hashable {
    var onboardingDone = false
    var soundsOn = true
    var hapticsOn = true
    var remindHour = 10
    var tones: [SoundEvent: SoundTone] = [:]
    var seasonBudgets: [Season: Double] = [:]

    func tone(for event: SoundEvent) -> SoundTone {
        tones[event] ?? event.defaultTone
    }
}
