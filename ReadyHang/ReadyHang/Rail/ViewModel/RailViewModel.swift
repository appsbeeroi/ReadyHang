import SwiftUI
import Combine

final class RailViewModel: ObservableObject {
    @Published var path: [AppRoute] = []
    @Published var search = ""
    @Published var filter: RailFilter = .all
    @Published var sort: RailSort = .pickup
    @Published var shopFilter: UUID?
    @Published var form: DropFormRoute?
    @Published var holdPick: IDRef?

    private let store: DataStore
    private let dialogs: DialogCenter
    private var bag = Set<AnyCancellable>()

    init(store: DataStore = .shared, dialogs: DialogCenter = .shared) {
        self.store = store
        self.dialogs = dialogs
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var caption: String {
        let ready = store.activeDrops.filter { store.status($0) == .ready }.count
        let total = store.activeDrops.count
        if total == 0 { return "Nothing hanging" }
        return ready > 0 ? "\(ready) ready of \(total)" : "\(total) on the hook"
    }

    var isEmpty: Bool {
        store.activeDrops.isEmpty
    }

    var bulbs: [RailShopBulb] {
        let grouped = Dictionary(grouping: store.activeDrops, by: \.shopID)
        return grouped.compactMap { id, drops in
            store.shop(id).map { RailShopBulb(id: id, name: $0.name, count: drops.count) }
        }
        .sorted { $0.count == $1.count ? $0.name < $1.name : $0.count > $1.count }
    }

    var bundles: [RailBundle] {
        let ready = store.activeDrops.filter { [.ready, .storage].contains(store.status($0)) }
        let grouped = Dictionary(grouping: ready, by: \.shopID)
        return grouped.compactMap { id, drops in
            guard drops.count >= 2, let shop = store.shop(id) else { return nil }
            if let shopFilter, shopFilter != id { return nil }
            let names = drops.map { store.pieceName($0) }.joined(separator: ", ")
            return RailBundle(id: id, shopName: shop.name, dropIDs: drops.map(\.id), pieces: names)
        }
        .sorted { $0.dropIDs.count > $1.dropIDs.count }
    }

    var cards: [TicketCardContent] {
        var drops = store.activeDrops
        if let shopFilter {
            drops = drops.filter { $0.shopID == shopFilter }
        }
        if let status = filter.status {
            drops = drops.filter { store.status($0) == status }
        }
        let query = search.trimmed
        if !query.isEmpty {
            drops = drops.filter { drop in
                store.pieceName(drop).localizedCaseInsensitiveContains(query)
                    || (store.shop(drop.shopID)?.name.localizedCaseInsensitiveContains(query) ?? false)
                    || drop.note.localizedCaseInsensitiveContains(query)
            }
        }
        switch sort {
        case .pickup:
            drops.sort { $0.readyOn < $1.readyOn }
        case .dropped:
            drops.sort { $0.droppedOn > $1.droppedOn }
        case .fee:
            drops.sort { store.holdUntil($0) < store.holdUntil($1) }
        }
        return drops.map { store.card($0) }
    }

    func count(_ filter: RailFilter) -> Int {
        var drops = store.activeDrops
        if let shopFilter {
            drops = drops.filter { $0.shopID == shopFilter }
        }
        guard let status = filter.status else { return drops.count }
        return drops.filter { store.status($0) == status }.count
    }

    var resultsCaption: String {
        let count = cards.count
        return count == 1 ? "1 ticket" : "\(count) tickets"
    }

    func toggleShop(_ id: UUID?) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            shopFilter = shopFilter == id ? nil : id
        }
    }

    func setFilter(_ value: RailFilter) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            filter = value
        }
    }

    func setSort(_ value: RailSort) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            sort = value
        }
    }

    func newDrop() {
        form = .new(shopID: shopFilter)
    }

    func open(_ id: UUID) {
        HapticService.tap()
        path.append(.ticket(id))
    }

    func openBundle(_ shopID: UUID) {
        HapticService.tap()
        path.append(.bundle(shopID))
    }

    func collect(_ id: UUID) {
        CollectFlow.confirm([id], store: store, present: dialogs.show)
    }

    func collectBundle(_ bundle: RailBundle) {
        CollectFlow.confirm(bundle.dropIDs, store: store, present: dialogs.show)
    }

    func askHold(_ id: UUID) {
        holdPick = IDRef(id: id)
    }

    func holdInitial(_ id: UUID) -> Date {
        store.drop(id).map { store.holdUntil($0) } ?? Date()
    }

    func holdMinimum(_ id: UUID) -> Date? {
        store.drop(id)?.readyOn
    }

    func setHold(_ id: UUID, _ date: Date) {
        store.setHoldUntil(id, date)
        HapticService.success()
        dialogs.toast(ToastConfig(symbol: "calendar.badge.checkmark", message: "Free until \(date.shortDay)"))
    }
}
