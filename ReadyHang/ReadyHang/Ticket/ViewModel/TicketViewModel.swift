import SwiftUI
import Combine

final class TicketViewModel: ObservableObject {
    @Published var form: DropFormRoute?
    @Published var holdPick = false
    @Published var readyPick = false
    @Published private(set) var shouldPop = false

    let dropID: UUID
    private let store: DataStore
    private let dialogs: DialogCenter
    private var bag = Set<AnyCancellable>()

    init(dropID: UUID, store: DataStore = .shared, dialogs: DialogCenter = .shared) {
        self.dropID = dropID
        self.store = store
        self.dialogs = dialogs
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var drop: Drop? {
        store.drop(dropID)
    }

    var card: TicketCardContent? {
        drop.map { store.card($0) }
    }

    var shop: Shop? {
        store.shop(drop?.shopID)
    }

    var photo: UIImage? {
        PhotoStore.shared.image(drop?.photoName)
    }

    var isCollected: Bool {
        drop?.isCollected ?? false
    }

    var hasCustomHold: Bool {
        drop?.holdUntil != nil
    }

    var steps: [TicketStep] {
        guard let drop else { return [] }
        let today = Date().dayStart
        let hold = store.holdUntil(drop)
        var result = [
            TicketStep(id: 0, title: "Dropped off", date: drop.droppedOn, detail: shop?.name ?? "", color: .lilac, isDone: true),
            TicketStep(
                id: 1,
                title: "Ready to collect",
                date: drop.readyOn,
                detail: drop.readyOn.dayStart > today ? "In \(today.days(until: drop.readyOn).plural("day"))" : "From this day",
                color: .gold,
                isDone: drop.readyOn.dayStart <= today
            ),
            TicketStep(
                id: 2,
                title: hasCustomHold ? "They hold it until" : "Last free day",
                date: hold,
                detail: storageDetail(drop, hold: hold),
                color: .cherry,
                isDone: today > hold
            )
        ]
        if let collected = drop.collectedOn {
            result.append(TicketStep(id: 3, title: "Collected", date: collected, detail: "Home safe", color: .pine, isDone: true))
        }
        return result
    }

    private func storageDetail(_ drop: Drop, hold: Date) -> String {
        if let fee = store.shop(drop.shopID)?.feePerDay, fee > 0 {
            return "Then \(fee.money) a day"
        }
        return "Storage may be charged after"
    }

    var feeLine: String? {
        guard let drop, !drop.isCollected else { return nil }
        let days = store.feeDays(drop)
        guard days > 0 else { return nil }
        if let fee = store.feeEstimate(drop) {
            return "\(days.plural("storage day")) so far · about \(fee.money)"
        }
        return "\(days.plural("storage day")) so far"
    }

    var priceLine: String {
        drop?.price.map { $0.money } ?? "Not set"
    }

    var note: String {
        drop?.note ?? ""
    }

    var holdInitial: Date {
        drop.map { store.holdUntil($0) } ?? Date()
    }

    func collect() {
        CollectFlow.confirm([dropID], store: store, present: dialogs.show)
    }

    func undoCollect() {
        store.uncollect(dropID)
        HapticService.tap()
        dialogs.toast(ToastConfig(symbol: "arrow.uturn.backward", message: "Back on the rail"))
    }

    func setHold(_ date: Date) {
        store.setHoldUntil(dropID, date)
        HapticService.success()
    }

    func resetHold() {
        store.setHoldUntil(dropID, nil)
        HapticService.tap()
    }

    func setReady(_ date: Date) {
        store.setReadyOn(dropID, date)
        HapticService.success()
    }

    func edit() {
        form = .edit(dropID)
    }

    func sendAgain() {
        guard let drop else { return }
        form = .again(pieceID: drop.pieceID, shopID: drop.shopID)
    }

    func setPhoto(_ image: UIImage) {
        guard let name = PhotoStore.shared.save(image) else { return }
        store.setPhoto(dropID, name)
        HapticService.success()
    }

    func removePhoto() {
        store.setPhoto(dropID, nil)
    }

    func askDelete() {
        guard let drop else { return }
        dialogs.show(DialogConfig(
            art: .elementTicket,
            title: "Tear up this ticket?",
            message: "\(store.pieceName(drop)) and its photo will be removed for good.",
            tone: .danger,
            confirmTitle: "Delete ticket",
            cancelTitle: "Keep it"
        ) { [weak self] in
            guard let self else { return }
            self.shouldPop = true
            SoundService.shared.play(.ticketTear)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.store.deleteDrop(self.dropID)
            }
        })
    }
}
