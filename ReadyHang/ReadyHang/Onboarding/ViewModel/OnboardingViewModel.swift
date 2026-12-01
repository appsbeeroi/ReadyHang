import SwiftUI
import Combine

final class OnboardingViewModel: ObservableObject {
    @Published var index = 0
    @Published private(set) var isAsking = false

    let pages = OnboardingPage.all
    private let onFinish: () -> Void

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    var isLast: Bool {
        index == pages.count - 1
    }

    var page: OnboardingPage {
        pages[index]
    }

    var primaryTitle: String {
        isLast ? "Turn on reminders" : "Next"
    }

    func next() {
        SoundService.shared.play(.hangerTick)
        HapticService.tap()
        if isLast {
            enableReminders()
        } else {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
                index += 1
            }
        }
    }

    func skip() {
        HapticService.tap()
        withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
            index = pages.count - 1
        }
    }

    func finishQuietly() {
        SoundService.shared.play(.ribbonPop)
        onFinish()
    }

    private func enableReminders() {
        guard !isAsking else { return }
        isAsking = true
        Task {
            _ = await ReminderScheduler.shared.requestAccess()
            SoundService.shared.play(.sleighBell)
            HapticService.success()
            isAsking = false
            onFinish()
        }
    }
}
