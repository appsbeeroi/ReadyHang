import SwiftUI
import Combine

final class TonePickerViewModel: ObservableObject {
    @Published private(set) var selected: SoundTone
    @Published private(set) var playing: SoundTone?

    let event: SoundEvent
    let tones = SoundTone.selectable
    private let store: DataStore

    init(event: SoundEvent, store: DataStore = .shared) {
        self.event = event
        self.store = store
        selected = store.settings.tone(for: event)
    }

    var title: String {
        "\(event.title) sound"
    }

    func choose(_ tone: SoundTone) {
        HapticService.select()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            selected = tone
            playing = tone
        }
        SoundService.shared.preview(tone)
        store.updateSettings { $0.tones[event] = tone }
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 900_000_000)
            withAnimation(.easeOut(duration: 0.3)) {
                if self?.playing == tone { self?.playing = nil }
            }
        }
    }

    func reset() {
        choose(event.defaultTone)
    }
}
