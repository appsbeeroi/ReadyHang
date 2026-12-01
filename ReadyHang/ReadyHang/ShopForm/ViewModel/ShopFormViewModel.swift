import SwiftUI
import Combine

final class ShopFormViewModel: ObservableObject {
    @Published var name = ""
    @Published var kind: ShopKind = .cleaner
    @Published var phone = ""
    @Published var address = ""
    @Published var note = ""
    @Published var stamp = ""
    @Published var promisedDays = 3
    @Published var holdDays = 30
    @Published var feeText = ""
    @Published private(set) var shouldClose = false

    let stampIdeas = ["Careful with silk", "Cash only", "Closed on Sundays", "Call before pickup", "Steam, no hot iron"]

    private let store: DataStore
    private var editing: Shop?

    init(route: ShopFormRoute, store: DataStore = .shared) {
        self.store = store
        if case .edit(let id) = route, let shop = store.shop(id) {
            editing = shop
            name = shop.name
            kind = shop.kind
            phone = shop.phone
            address = shop.address
            note = shop.note
            stamp = shop.stamp
            promisedDays = shop.promisedDays
            holdDays = shop.holdDays
            feeText = MoneyInput.text(shop.feePerDay)
        }
    }

    var title: String {
        editing == nil ? "New shop" : "Edit shop"
    }

    var canSave: Bool {
        !name.trimmed.isEmpty
    }

    var ruleLine: String {
        var line = "Ready in \(promisedDays.plural("day")), kept free for \(holdDays.plural("day")) after that"
        if let fee = MoneyInput.parse(feeText), fee > 0 {
            line += ", then \(fee.money) a day"
        }
        return line
    }

    func useStamp(_ idea: String) {
        HapticService.select()
        stamp = idea
    }

    func save() {
        guard canSave else { return }
        var shop = editing ?? Shop(name: name.trimmed)
        shop.name = name.trimmed
        shop.kind = kind
        shop.phone = phone.trimmed
        shop.address = address.trimmed
        shop.note = note.trimmed
        shop.stamp = stamp.trimmed
        shop.promisedDays = promisedDays
        shop.holdDays = holdDays
        shop.feePerDay = MoneyInput.parse(feeText)
        store.saveShop(shop)
        SoundService.shared.play(.ribbonPop)
        HapticService.success()
        DialogCenter.shared.toast(ToastConfig(symbol: "storefront", message: editing == nil ? "\(shop.name) added" : "\(shop.name) updated"))
        shouldClose = true
    }
}
