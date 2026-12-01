import SwiftUI
import Combine

final class WalkBundleViewModel: ObservableObject {
    @Published private(set) var picked: Set<UUID> = []
    @Published var walkSheet: IDRef?
    @Published var dayPick = false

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
        picked = Set(drops.map(\.id))
    }

    var shop: Shop? {
        store.shop(shopID)
    }

    var drops: [Drop] {
        store.drops(of: shopID)
            .filter { !$0.isCollected && [.ready, .storage].contains(store.status($0)) }
            .sorted { $0.readyOn < $1.readyOn }
    }

    var cards: [TicketCardContent] {
        drops.map { store.card($0) }
    }

    var pickedCount: Int {
        drops.filter { picked.contains($0.id) }.count
    }

    var total: String? {
        let sum = drops.filter { picked.contains($0.id) }.compactMap(\.price).reduce(0, +)
        return sum > 0 ? sum.money : nil
    }

    var stamp: String? {
        guard let stamp = shop?.stamp, !stamp.isEmpty else { return nil }
        return stamp
    }

    func isPicked(_ id: UUID) -> Bool {
        picked.contains(id)
    }

    func toggle(_ id: UUID) {
        HapticService.select()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if picked.contains(id) {
                picked.remove(id)
            } else {
                picked.insert(id)
            }
        }
    }

    func collectPicked() {
        let ids = drops.map(\.id).filter { picked.contains($0) }
        CollectFlow.confirm(ids, store: store, present: dialogs.show)
    }

    func walkToday() {
        let ids = drops.map(\.id).filter { picked.contains($0) }
        guard !ids.isEmpty else { return }
        let id = store.planWalk(on: Date(), dropIDs: ids)
        HapticService.success()
        walkSheet = IDRef(id: id)
    }

    func plan(on day: Date) {
        let ids = drops.map(\.id).filter { picked.contains($0) }
        guard !ids.isEmpty else { return }
        store.planWalk(on: day, dropIDs: ids)
        HapticService.success()
        dialogs.toast(ToastConfig(symbol: "figure.walk", message: "Walk planned for \(day.weekdayDay)"))
    }
}
