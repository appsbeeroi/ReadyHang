import SwiftUI
import Combine

final class PieceViewModel: ObservableObject {
    @Published var noteText = ""
    @Published var form: DropFormRoute?
    @Published var priceEditing: UUID?
    @Published var priceText = ""
    @Published var isRenaming = false
    @Published var nameText = ""

    let pieceID: UUID
    private let store: DataStore
    private let dialogs: DialogCenter
    private var bag = Set<AnyCancellable>()

    init(pieceID: UUID, store: DataStore = .shared, dialogs: DialogCenter = .shared) {
        self.pieceID = pieceID
        self.store = store
        self.dialogs = dialogs
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var piece: Piece? {
        store.piece(pieceID)
    }

    var kind: GarmentKind? {
        store.kind(piece?.kindID)
    }

    var kinds: [GarmentKind] {
        store.visibleKinds
    }

    var drops: [Drop] {
        store.drops(ofPiece: pieceID)
    }

    var totalSpent: String {
        let sum = drops.compactMap(\.price).reduce(0, +)
        return sum > 0 ? sum.money : "—"
    }

    var averageWait: String {
        guard !drops.isEmpty else { return "—" }
        let avg = Double(drops.map { max(0, $0.droppedOn.days(until: $0.readyOn)) }.reduce(0, +)) / Double(drops.count)
        return String(format: "%.1f d", avg)
    }

    var favoriteShop: String {
        let counts = Dictionary(grouping: drops, by: \.shopID).mapValues(\.count)
        guard let top = counts.max(by: { $0.value < $1.value }) else { return "—" }
        return store.shop(top.key)?.name ?? "—"
    }

    func shopName(_ drop: Drop) -> String {
        store.shop(drop.shopID)?.name ?? ""
    }

    func status(_ drop: Drop) -> DropStatus {
        store.status(drop)
    }

    func setSeason(_ season: Season) {
        guard var piece else { return }
        HapticService.select()
        piece.season = piece.season == season ? nil : season
        store.savePiece(piece)
    }

    func setKind(_ id: UUID) {
        guard var piece else { return }
        HapticService.select()
        piece.kindID = id
        store.savePiece(piece)
    }

    func startRename() {
        nameText = piece?.name ?? ""
        withAnimation(.snappy) { isRenaming = true }
    }

    func saveName() {
        guard var piece, !nameText.trimmed.isEmpty else { return }
        piece.name = nameText.trimmed
        store.savePiece(piece)
        HapticService.success()
        withAnimation(.snappy) { isRenaming = false }
    }

    func addNote() {
        guard !noteText.trimmed.isEmpty else { return }
        store.addNote(noteText, to: pieceID)
        SoundService.shared.play(.ribbonPop)
        HapticService.success()
        noteText = ""
    }

    func deleteNote(_ id: UUID) {
        store.deleteNote(id, from: pieceID)
        HapticService.tap()
    }

    func editPrice(_ drop: Drop) {
        priceText = MoneyInput.text(drop.price)
        withAnimation(.snappy) { priceEditing = drop.id }
    }

    func savePrice() {
        guard let id = priceEditing else { return }
        store.setPrice(id, MoneyInput.parse(priceText))
        HapticService.success()
        withAnimation(.snappy) { priceEditing = nil }
    }

    func sendAgain() {
        form = .again(pieceID: pieceID, shopID: drops.first?.shopID)
    }

    func toggleRetire() {
        guard var piece else { return }
        if piece.isRetired {
            piece.isRetired = false
            store.savePiece(piece)
            HapticService.success()
            dialogs.toast(ToastConfig(symbol: "arrow.uturn.backward", message: "\(piece.name) is back in rotation"))
            return
        }
        dialogs.show(DialogConfig(
            art: .elementHanger,
            title: "Retire \(piece.name)?",
            message: "Gave it away or it wore out? The history stays, but it won’t be suggested for new drops.",
            confirmTitle: "Retire piece",
            cancelTitle: "Keep it"
        ) { [weak self] in
            piece.isRetired = true
            self?.store.savePiece(piece)
            SoundService.shared.play(.cocoaThud)
        })
    }
}
