import UIKit

enum HapticService {
    static func tap() {
        guard DataStore.shared.settings.hapticsOn else { return }
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }

    static func select() {
        guard DataStore.shared.settings.hapticsOn else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func success() {
        guard DataStore.shared.settings.hapticsOn else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard DataStore.shared.settings.hapticsOn else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
