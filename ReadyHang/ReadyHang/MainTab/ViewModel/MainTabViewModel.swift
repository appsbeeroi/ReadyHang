import SwiftUI
import Combine

final class MainTabViewModel: ObservableObject {
    @Published private(set) var tab: AppTab = .rail
    @Published private(set) var direction: CGFloat = 1
    @Published private(set) var swingKick: Double = 0

    let dialogs: DialogCenter
    private var bag = Set<AnyCancellable>()

    init(dialogs: DialogCenter = .shared) {
        self.dialogs = dialogs
        dialogs.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var dialog: DialogConfig? {
        dialogs.dialog
    }

    var toast: ToastConfig? {
        dialogs.toast
    }

    func select(_ next: AppTab) {
        guard next != tab else { return }
        direction = next.rawValue > tab.rawValue ? 1 : -1
        SoundService.shared.play(.hangerTick)
        HapticService.select()
        DispatchQueue.main.async {
            withAnimation(.spring(response: 0.52, dampingFraction: 0.82)) {
                self.tab = next
            }
            self.swingKick = Double(self.direction) * 14
            withAnimation(.interpolatingSpring(stiffness: 170, damping: 6)) {
                self.swingKick = 0
            }
        }
    }

    func dismissDialog() {
        dialogs.dismissDialog()
    }

    func dismissToast() {
        dialogs.dismissToast()
    }
}
