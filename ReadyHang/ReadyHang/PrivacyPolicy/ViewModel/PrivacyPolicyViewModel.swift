import SwiftUI
import Combine

final class PrivacyPolicyViewModel: ObservableObject {
    @Published var progress: Double = 0
    @Published var isLoading = true
    @Published var failed = false
    @Published private(set) var reloadToken = UUID()

    let url = URL(string: "https://wiertionde.com/privacy/policy")!

    func began() {
        withAnimation(.easeOut(duration: 0.2)) {
            isLoading = true
            failed = false
        }
    }

    func update(progress value: Double) {
        withAnimation(.easeOut(duration: 0.25)) {
            progress = value
        }
    }

    func finished() {
        withAnimation(.easeOut(duration: 0.35)) {
            isLoading = false
            progress = 1
        }
    }

    func fail() {
        HapticService.warning()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            isLoading = false
            failed = true
        }
    }

    func reload() {
        HapticService.tap()
        progress = 0
        began()
        reloadToken = UUID()
    }
}
