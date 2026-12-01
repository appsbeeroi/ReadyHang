import SwiftUI
import Combine

final class ShopPageViewModel: ObservableObject {
    @Published var dropForm: DropFormRoute?
    @Published var shopForm: ShopFormRoute?

    let shopID: UUID
    private let store: DataStore
    private let dialogs: DialogCenter
    private var bag = Set<AnyCancellable>()

    init(shopID: UUID, store: DataStore = .shared, dialogs: DialogCenter = .shared) {
        self.shopID = shopID
        self.store = store
        self.dialogs = dialogs
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var shop: Shop? {
        store.shop(shopID)
    }

    var hanging: [TicketCardContent] {
        store.drops(of: shopID).filter { !$0.isCollected }.sorted { $0.readyOn < $1.readyOn }.map { store.card($0) }
    }

    var history: [Drop] {
        store.drops(of: shopID).filter(\.isCollected).sorted { ($0.collectedOn ?? .distantPast) > ($1.collectedOn ?? .distantPast) }
    }

    func pieceName(_ drop: Drop) -> String {
        store.pieceName(drop)
    }

    var actualDays: Double? {
        let drops = store.drops(of: shopID)
        guard !drops.isEmpty else { return nil }
        let total = drops.map { Double(max(0, $0.droppedOn.days(until: $0.readyOn))) }.reduce(0, +)
        return total / Double(drops.count)
    }

    var promiseLine: String {
        guard let shop else { return "" }
        guard let actual = actualDays else { return "No drops yet to compare with the promise." }
        let rounded = (actual * 10).rounded() / 10
        let text = rounded.truncatingRemainder(dividingBy: 1) == 0 ? "\(Int(rounded))" : String(format: "%.1f", rounded)
        if rounded <= Double(shop.promisedDays) {
            return "Promised \(shop.promisedDays.plural("day")), your tickets say \(text). Right on time."
        }
        return "Promised \(shop.promisedDays.plural("day")), your tickets say \(text). Plan a little extra."
    }

    var promiseRatio: Double {
        guard let shop, let actual = actualDays else { return 0 }
        let top = max(Double(shop.promisedDays), actual, 1)
        return actual / top
    }

    var promisedRatio: Double {
        guard let shop, let actual = actualDays else { return 1 }
        let top = max(Double(shop.promisedDays), actual, 1)
        return Double(shop.promisedDays) / top
    }

    var totalSpent: String? {
        let sum = store.drops(of: shopID).compactMap(\.price).reduce(0, +)
        return sum > 0 ? sum.money : nil
    }

    var phoneURL: URL? {
        guard let phone = shop?.phone, !phone.isEmpty else { return nil }
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        return URL(string: "tel:\(digits)")
    }

    var feeLine: String {
        guard let shop else { return "" }
        if let fee = shop.feePerDay, fee > 0 {
            return "Free for \(shop.holdDays.plural("day")), then \(fee.money) a day"
        }
        return "Free for \(shop.holdDays.plural("day")) after ready"
    }

    func newDrop() {
        dropForm = .new(shopID: shopID)
    }

    func edit() {
        shopForm = .edit(shopID)
    }

    func collect(_ id: UUID) {
        CollectFlow.confirm([id], store: store, present: dialogs.show)
    }

    func toggleArchive() {
        guard let shop else { return }
        if shop.isArchived {
            store.setArchived(shopID, false)
            HapticService.success()
            dialogs.toast(ToastConfig(symbol: "tray.and.arrow.up", message: "\(shop.name) is back"))
            return
        }
        let active = hanging.count
        dialogs.show(DialogConfig(
            art: .elementSpool,
            title: "Archive \(shop.name)?",
            message: active > 0 ? "\(active.plural("piece")) still hang there. They stay on your rail, the shop just leaves the list." : "Past pickups stay in your history. You can bring the shop back any time.",
            tone: active > 0 ? .danger : .normal,
            confirmTitle: "Archive",
            cancelTitle: "Keep it"
        ) { [weak self] in
            guard let self else { return }
            self.store.setArchived(self.shopID, true)
            SoundService.shared.play(.cocoaThud)
        })
    }
}
