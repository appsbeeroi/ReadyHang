import SwiftUI
import Combine

final class DialogCenter: ObservableObject {
    static let shared = DialogCenter()

    @Published var dialog: DialogConfig?
    @Published var toast: ToastConfig?

    private var toastTask: Task<Void, Never>?

    func show(_ config: DialogConfig) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
            dialog = config
        }
    }

    func dismissDialog() {
        withAnimation(.easeInOut(duration: 0.22)) {
            dialog = nil
        }
    }

    func toast(_ config: ToastConfig) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            toast = config
        }
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 3_200_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.3)) {
                self?.toast = nil
            }
        }
    }

    func dismissToast() {
        toastTask?.cancel()
        withAnimation(.easeInOut(duration: 0.25)) {
            toast = nil
        }
    }
}
