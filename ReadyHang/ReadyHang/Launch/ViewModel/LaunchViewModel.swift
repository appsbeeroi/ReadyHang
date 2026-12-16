import SwiftUI
import Combine
import AppsFlyerLib

@MainActor
final class LaunchViewModel: ObservableObject {
    enum Lane: Equatable {
        case preparing
        case native
        case page
    }

    @Published private(set) var phase: LaunchPhase = .loading
    @Published private(set) var lane: Lane = .preparing
    @Published private(set) var holding = false
    @Published private(set) var litBulbs = 0
    @Published private(set) var line = "Warming up the rail"
    @Published private(set) var revealed = false
    @Published private(set) var progress: Double = 0

    let bulbCount = 7
    let glass = PressGlass()

    var subtitle: String {
        StarchTuning.railTagline
    }

    private let store: DataStore
    private let lines = [
        "Warming up the rail",
        "Untangling the garland",
        "Sorting your tickets",
        "Polishing the hangers",
        "Almost on the hook"
    ]
    private var started = false
    private var arrival: Arrival = .none

    init(store: DataStore = .shared) {
        self.store = store
        glass.onClose = { [weak self] in
            self?.closePage()
        }
        if let kept = CreaseKeep.kept {
            arrival = .page(kept)
            glass.open(kept)
            lane = .page
        }
    }

    func start() async {
        guard !started else { return }
        started = true
        withAnimation(.spring(response: 0.9, dampingFraction: 0.8)) {
            revealed = true
        }
        store.load()
        SoundService.shared.prepare()
        runVisuals()
        if case .page = lane {
            await wakeOnly()
            return
        }
        holding = true
        Task { await depart() }
        Task { await runMeter() }
    }

    func finishOnboarding() {
        store.updateSettings { $0.onboardingDone = true }
        withAnimation(.easeInOut(duration: 0.7)) {
            phase = .main
        }
    }

    private func runVisuals() {
        Task { [weak self] in
            guard let self else { return }
            for step in 1...bulbCount {
                try? await Task.sleep(nanoseconds: 290_000_000)
                withAnimation(.easeOut(duration: 0.25)) {
                    self.litBulbs = step
                    self.line = self.lines[min(self.lines.count - 1, (step - 1) * self.lines.count / self.bulbCount)]
                }
            }
            SoundService.shared.play(.garlandSparkle)
        }
    }

    private func depart() async {
        let mark = await PressConsent.mark()
        ring()
        if let kept = CreaseKeep.kept {
            accept(kept)
            return
        }
        let watch = Task { [weak self] in
            try? await Task.sleep(for: .seconds(20))
            guard !Task.isCancelled else { return }
            self?.giveUp()
        }
        let found = await StarchSounding.listen(mark)
        watch.cancel()
        if let found {
            accept(found)
        } else {
            giveUp()
        }
    }

    private func wakeOnly() async {
        _ = await PressConsent.mark()
        ring()
    }

    private func ring() {
        let identity = AppsFlyerLib.shared().getAppsFlyerUID()
        SteamBell.bind(identity)
        SteamBell.ask()
    }

    private func accept(_ page: URL) {
        guard case .none = arrival else { return }
        arrival = .page(page)
        CreaseKeep.keep(page)
        glass.open(page)
        lane = .page
    }

    private func giveUp() {
        guard case .none = arrival else { return }
        arrival = .native
    }

    private func runMeter() async {
        let began = Date()
        var lastTick = began
        while true {
            try? await Task.sleep(for: .milliseconds(33))
            if Task.isCancelled { return }
            let now = Date()
            let elapsed = now.timeIntervalSince(began)
            let step = now.timeIntervalSince(lastTick)
            lastTick = now
            if destinationReady {
                progress += (1 - progress) * min(1, step / 0.45)
                if progress >= 0.997 {
                    progress = 1
                    reveal()
                    return
                }
            } else {
                let aimed = 0.92 * (1 - exp(-elapsed / 7))
                if aimed > progress { progress = aimed }
            }
        }
    }

    private var destinationReady: Bool {
        switch arrival {
        case .none: false
        case .native: true
        case .page: glass.settled || glass.failed
        }
    }

    private func reveal() {
        holding = false
        if case .native = arrival {
            openNative()
            lane = .native
        }
    }

    private func closePage() {
        CreaseKeep.release()
        openNative()
        lane = .native
        holding = false
    }

    private func openNative() {
        phase = store.settings.onboardingDone ? .main : .onboarding
    }
}

private enum Arrival: Equatable {
    case none
    case native
    case page(URL)
}
