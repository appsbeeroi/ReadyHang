import SwiftUI
import Combine

final class WalkSlipViewModel: ObservableObject {
    @Published var dialog: DialogConfig?
    @Published private(set) var shouldClose = false

    let walkID: UUID
    private let store: DataStore
    private var bag = Set<AnyCancellable>()

    init(walkID: UUID, store: DataStore = .shared) {
        self.walkID = walkID
        self.store = store
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var walk: Walk? {
        store.walk(walkID)
    }

    var title: String {
        walk.map { $0.day.isSameDay(as: Date()) ? "Today’s walk" : "Walk · \($0.day.shortDay)" } ?? "Walk"
    }

    var isClosed: Bool {
        walk?.isClosed ?? true
    }

    var stops: [WalkStop] {
        guard let walk else { return [] }
        return walk.shopOrder.compactMap { shopID in
            let items = walk.dropIDs.compactMap { store.drop($0) }.filter { $0.shopID == shopID }.map { drop in
                WalkItem(
                    id: drop.id,
                    piece: store.pieceName(drop),
                    thread: store.kind(store.piece(drop.pieceID)?.kindID)?.thread ?? .lilac,
                    price: drop.price,
                    fee: store.feeEstimate(drop),
                    photoName: drop.photoName
                )
            }
            guard !items.isEmpty else { return nil }
            let shop = store.shop(shopID)
            return WalkStop(id: shopID, name: shop?.name ?? "Shop", stamp: shop?.stamp ?? "", items: items)
        }
    }

    var totalCount: Int {
        walk?.dropIDs.count ?? 0
    }

    var checkedCount: Int {
        guard let walk else { return 0 }
        return walk.dropIDs.filter { walk.checkedIDs.contains($0) }.count
    }

    var progress: Double {
        totalCount == 0 ? 0 : Double(checkedCount) / Double(totalCount)
    }

    var amountLine: String {
        let all = stops.flatMap(\.items)
        let total = all.compactMap(\.price).reduce(0, +) + all.compactMap(\.fee).reduce(0, +)
        let paid = all.filter { isChecked($0.id) }.map { ($0.price ?? 0) + ($0.fee ?? 0) }.reduce(0, +)
        guard total > 0 else { return "\(checkedCount) of \(totalCount) picked up" }
        return "\(paid.money) of \(total.money) settled"
    }

    func isChecked(_ id: UUID) -> Bool {
        walk?.checkedIDs.contains(id) ?? false
    }

    func photo(_ name: String?) -> UIImage? {
        PhotoStore.shared.image(name)
    }

    func toggle(_ id: UUID) {
        guard !isClosed else { return }
        SoundService.shared.play(.hangerTick)
        HapticService.select()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
            store.toggleCheck(id, in: walkID)
        }
    }

    func move(_ shopID: UUID, by offset: Int) {
        HapticService.select()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.moveShop(shopID, by: offset, in: walkID)
        }
    }

    func canMove(_ shopID: UUID, by offset: Int) -> Bool {
        guard let order = walk?.shopOrder, let index = order.firstIndex(of: shopID) else { return false }
        return order.indices.contains(index + offset)
    }

    func askClose() {
        let left = totalCount - checkedCount
        guard checkedCount > 0 else { return }
        if left == 0 {
            close()
        } else {
            dialog = DialogConfig(
                art: .elementHanger,
                title: "Close with \(left.plural("piece")) left?",
                message: "Only ticked pieces move to Kept. The rest stay on the rail for another walk.",
                confirmTitle: "Close the walk",
                cancelTitle: "Keep walking"
            ) { [weak self] in
                self?.close()
            }
        }
    }

    private func close() {
        let count = checkedCount
        store.closeWalk(walkID)
        SoundService.shared.play(.walkClosed)
        HapticService.success()
        dialog = DialogConfig(
            art: .elementSeal,
            title: "Walk closed",
            message: "\(count.plural("piece")) came home. Nice and tidy for the holidays.",
            tone: .success,
            confirmTitle: "Done",
            cancelTitle: nil
        ) { [weak self] in
            self?.shouldClose = true
        }
    }

    func askDelete() {
        dialog = DialogConfig(
            art: .elementSnowflake,
            title: "Cancel this walk?",
            message: "Tickets stay on the rail. Only the plan for this day is removed.",
            tone: .danger,
            confirmTitle: "Cancel walk",
            cancelTitle: "Keep it"
        ) { [weak self] in
            guard let self else { return }
            self.store.deleteWalk(self.walkID)
            SoundService.shared.play(.ticketTear)
            self.shouldClose = true
        }
    }
}
