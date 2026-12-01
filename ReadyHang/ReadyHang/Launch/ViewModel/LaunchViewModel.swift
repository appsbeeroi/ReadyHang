import SwiftUI
import Combine

final class LaunchViewModel: ObservableObject {
    @Published private(set) var phase: LaunchPhase = .loading
    @Published private(set) var litBulbs = 0
    @Published private(set) var line = "Warming up the rail"
    @Published private(set) var revealed = false

    let bulbCount = 7

    private let store: DataStore
    private let lines = [
        "Warming up the rail",
        "Untangling the garland",
        "Sorting your tickets",
        "Polishing the hangers",
        "Almost on the hook"
    ]
    private var started = false

    init(store: DataStore = .shared) {
        self.store = store
    }

    func start() async {
        guard !started else { return }
        started = true
        withAnimation(.spring(response: 0.9, dampingFraction: 0.8)) {
            revealed = true
        }
        store.load()
        SoundService.shared.prepare()
        for step in 1...bulbCount {
            try? await Task.sleep(nanoseconds: 290_000_000)
            withAnimation(.easeOut(duration: 0.25)) {
                litBulbs = step
                line = lines[min(lines.count - 1, (step - 1) * lines.count / bulbCount)]
            }
        }
        SoundService.shared.play(.garlandSparkle)
        try? await Task.sleep(nanoseconds: 520_000_000)
        withAnimation(.easeInOut(duration: 0.7)) {
            phase = store.settings.onboardingDone ? .main : .onboarding
        }
    }

    func finishOnboarding() {
        store.updateSettings { $0.onboardingDone = true }
        withAnimation(.easeInOut(duration: 0.7)) {
            phase = .main
        }
    }
}
