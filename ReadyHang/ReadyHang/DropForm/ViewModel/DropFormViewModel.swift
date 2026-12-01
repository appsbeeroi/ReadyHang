import SwiftUI
import Combine

final class DropFormViewModel: ObservableObject {
    @Published var pieceName = ""
    @Published var kindID: UUID?
    @Published private(set) var shopID: UUID?
    @Published var isNewShop = false
    @Published var newShopName = ""
    @Published var newShopKind: ShopKind = .cleaner
    @Published var droppedOn = Date().dayStart {
        didSet { droppedChanged(from: oldValue) }
    }
    @Published var readyOn = Date().dayStart.adding(days: 3) {
        didSet { if !syncing { readyEdited = true } }
    }
    @Published var priceText = ""
    @Published var note = ""
    @Published private(set) var photo: UIImage?
    @Published var remind = true
    @Published var dialog: DialogConfig?
    @Published private(set) var shouldClose = false

    let route: DropFormRoute
    private let store: DataStore
    private var editing: Drop?
    private var readyEdited = false
    private var syncing = false
    private var photoChanged = false

    init(route: DropFormRoute, store: DataStore = .shared) {
        self.route = route
        self.store = store
        load()
    }

    var title: String {
        switch route {
        case .new: "New drop"
        case .edit: "Edit drop"
        case .again: "Send again"
        }
    }

    var saveTitle: String {
        switch route {
        case .edit: "Save changes"
        default: "Hang the ticket"
        }
    }

    var isEditing: Bool {
        editing != nil
    }

    var kinds: [GarmentKind] {
        store.visibleKinds
    }

    var shops: [Shop] {
        store.activeShops
    }

    var suggestions: [String] {
        let query = pieceName.trimmed
        let names = store.pieces.filter { !$0.isRetired }.map(\.name)
        let unique = Array(Set(names)).sorted()
        if query.isEmpty { return Array(unique.prefix(6)) }
        return Array(unique.filter { $0.localizedCaseInsensitiveContains(query) && $0.caseInsensitiveCompare(query) != .orderedSame }.prefix(6))
    }

    var promiseHint: String? {
        guard let shop = store.shop(shopID) else { return nil }
        return "\(shop.name) usually needs \(shop.promisedDays.plural("day"))"
    }

    var summary: String {
        let wait = droppedOn.days(until: readyOn)
        let holdDays = store.shop(shopID)?.holdDays ?? 30
        let free = readyOn.adding(days: holdDays)
        let waitText = wait <= 0 ? "Ready the same day" : "Ready in \(wait.plural("day"))"
        return "\(waitText) · free until \(free.shortDay)"
    }

    var remindHint: String {
        "At \(store.settings.remindHour):00 on \(readyOn.shortDay), and once more before storage starts"
    }

    var canSave: Bool {
        let hasShop = isNewShop ? !newShopName.trimmed.isEmpty : shopID != nil
        return !pieceName.trimmed.isEmpty && hasShop && readyOn >= droppedOn
    }

    var missingHint: String? {
        if pieceName.trimmed.isEmpty { return "Name the piece to hang the ticket" }
        if isNewShop ? newShopName.trimmed.isEmpty : shopID == nil { return "Pick a shop or add a new one" }
        return nil
    }

    func pickSuggestion(_ name: String) {
        pieceName = name
        if let piece = store.pieces.first(where: { $0.name == name && !$0.isRetired }) {
            kindID = piece.kindID ?? kindID
            if shopID == nil, let last = store.drops(ofPiece: piece.id).first {
                selectShop(last.shopID)
            }
        }
    }

    func selectKind(_ id: UUID) {
        kindID = kindID == id ? nil : id
    }

    func selectShop(_ id: UUID) {
        withAnimation(.snappy) {
            isNewShop = false
            shopID = id
        }
        applyPromise()
    }

    func startNewShop() {
        withAnimation(.snappy) {
            isNewShop = true
            shopID = nil
        }
    }

    func setPhoto(_ image: UIImage) {
        photo = image
        photoChanged = true
    }

    func removePhoto() {
        photo = nil
        photoChanged = true
    }

    func save() {
        guard canSave else { return }
        var resolvedShop = shopID
        if isNewShop {
            let shop = Shop(name: newShopName.trimmed, kind: newShopKind, promisedDays: max(1, droppedOn.days(until: readyOn)))
            store.saveShop(shop)
            resolvedShop = shop.id
        }
        guard let shopID = resolvedShop else { return }
        let pieceID = store.resolvePiece(named: pieceName, kindID: kindID)
        var photoName = editing?.photoName
        if photoChanged {
            photoName = photo.flatMap { PhotoStore.shared.save($0) }
        }
        var drop = editing ?? Drop(pieceID: pieceID, shopID: shopID, droppedOn: droppedOn, readyOn: readyOn)
        drop.pieceID = pieceID
        drop.shopID = shopID
        drop.droppedOn = droppedOn.dayStart
        drop.readyOn = readyOn.dayStart
        drop.price = MoneyInput.parse(priceText)
        drop.note = note.trimmed
        drop.remind = remind
        if photoChanged {
            if let old = editing?.photoName, old != photoName {
                PhotoStore.shared.delete(old)
            }
            drop.photoName = photoName
        }
        store.saveDrop(drop)
        if editing == nil {
            SoundService.shared.play(.hung)
            DialogCenter.shared.toast(ToastConfig(symbol: "hanger", message: "\(pieceName.trimmed) is on the rail"))
        } else {
            DialogCenter.shared.toast(ToastConfig(symbol: "pencil", message: "Ticket updated"))
        }
        HapticService.success()
        shouldClose = true
    }

    func askDelete() {
        guard let editing else { return }
        dialog = DialogConfig(
            art: .elementTicket,
            title: "Tear up this ticket?",
            message: "\(store.pieceName(editing)) and its photo will be removed for good.",
            tone: .danger,
            confirmTitle: "Delete ticket",
            cancelTitle: "Keep it"
        ) { [weak self] in
            self?.store.deleteDrop(editing.id)
            SoundService.shared.play(.ticketTear)
            self?.shouldClose = true
        }
    }

    private func load() {
        switch route {
        case .new(let preset):
            shopID = preset ?? (shops.count == 1 ? shops.first?.id : nil)
            isNewShop = shops.isEmpty
            kindID = kinds.first?.id
            applyPromise()
        case .edit(let id):
            guard let drop = store.drop(id) else { return }
            editing = drop
            let piece = store.piece(drop.pieceID)
            syncing = true
            pieceName = piece?.name ?? ""
            kindID = piece?.kindID
            shopID = drop.shopID
            droppedOn = drop.droppedOn
            readyOn = drop.readyOn
            priceText = MoneyInput.text(drop.price)
            note = drop.note
            remind = drop.remind
            photo = PhotoStore.shared.image(drop.photoName)
            syncing = false
            readyEdited = true
        case .again(let pieceID, let preset):
            let piece = store.piece(pieceID)
            pieceName = piece?.name ?? ""
            kindID = piece?.kindID ?? kinds.first?.id
            shopID = preset ?? store.drops(ofPiece: pieceID).first?.shopID
            isNewShop = shops.isEmpty
            if let last = store.drops(ofPiece: pieceID).first {
                note = last.note
            }
            applyPromise()
        }
    }

    private func applyPromise() {
        guard !readyEdited else { return }
        let days = store.shop(shopID)?.promisedDays ?? 3
        syncing = true
        readyOn = droppedOn.adding(days: days)
        syncing = false
    }

    private func droppedChanged(from old: Date) {
        guard !syncing else { return }
        if readyEdited {
            if readyOn < droppedOn {
                syncing = true
                readyOn = droppedOn
                syncing = false
            }
        } else {
            applyPromise()
        }
    }
}
