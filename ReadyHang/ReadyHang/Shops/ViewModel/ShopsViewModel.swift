import SwiftUI
import Combine

final class ShopsViewModel: ObservableObject {
    @Published var path: [AppRoute] = []
    @Published var search = ""
    @Published var sort: ShopSort = .onRail
    @Published var showArchived = false
    @Published var form: ShopFormRoute?

    private let store: DataStore
    private var bag = Set<AnyCancellable>()

    init(store: DataStore = .shared) {
        self.store = store
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var caption: String {
        let count = store.activeShops.count
        return count == 0 ? "Your spots" : "\(count.plural("spot")) you trust"
    }

    var isEmpty: Bool {
        store.shops.isEmpty
    }

    var cards: [ShopCard] {
        sorted(store.shops.filter { !$0.isArchived })
    }

    var archived: [ShopCard] {
        sorted(store.shops.filter(\.isArchived))
    }

    private func sorted(_ shops: [Shop]) -> [ShopCard] {
        let query = search.trimmed
        var list = shops.map(card)
        if !query.isEmpty {
            list = list.filter { $0.name.localizedCaseInsensitiveContains(query) || $0.stamp.localizedCaseInsensitiveContains(query) }
        }
        switch sort {
        case .onRail:
            list.sort { $0.onRail == $1.onRail ? $0.name < $1.name : $0.onRail > $1.onRail }
        case .nextPickup:
            list.sort { ($0.nextPickup ?? .distantFuture) < ($1.nextPickup ?? .distantFuture) }
        case .recent:
            list.sort { ($0.lastDrop ?? .distantPast) > ($1.lastDrop ?? .distantPast) }
        case .name:
            list.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
        return list
    }

    private func card(_ shop: Shop) -> ShopCard {
        let drops = store.drops(of: shop.id)
        let active = drops.filter { !$0.isCollected }
        return ShopCard(
            id: shop.id,
            name: shop.name,
            kind: shop.kind,
            stamp: shop.stamp,
            onRail: active.count,
            ready: active.filter { [.ready, .storage].contains(store.status($0)) }.count,
            nextPickup: active.map(\.readyOn).filter { $0.dayStart >= Date().dayStart }.min(),
            lastDrop: drops.map(\.droppedOn).max(),
            isArchived: shop.isArchived
        )
    }

    func setSort(_ value: ShopSort) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            sort = value
        }
    }

    func toggleArchived() {
        HapticService.select()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            showArchived.toggle()
        }
    }

    func newShop() {
        form = .new
    }

    func open(_ id: UUID) {
        HapticService.tap()
        path.append(.shop(id))
    }
}
