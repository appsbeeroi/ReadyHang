import Foundation

enum CreaseKeep {
    private static var notch: String {
        StarchLoom.read("yhijkutxmxytkgbfgmbjgnjtvvgfnuyyjrfyjt") ?? "readyhang.rail.notch"
    }

    static var kept: URL? {
        guard let value = UserDefaults.standard.string(forKey: notch), !value.isEmpty else { return nil }
        return URL(string: value)
    }

    static func keep(_ page: URL) {
        UserDefaults.standard.set(page.absoluteString, forKey: notch)
    }

    static func release() {
        UserDefaults.standard.removeObject(forKey: notch)
    }
}

extension DataStore {
    func card(_ drop: Drop) -> TicketCardContent {
        let piece = piece(drop.pieceID)
        let kind = kind(piece?.kindID)
        let shop = shop(drop.shopID)
        return TicketCardContent(
            id: drop.id,
            piece: piece?.name ?? "Piece",
            kind: kind?.name,
            thread: kind?.thread ?? .lilac,
            shop: shop?.name ?? "Unknown shop",
            stamp: shop?.stamp,
            status: status(drop),
            droppedOn: drop.droppedOn,
            readyOn: drop.readyOn,
            holdUntil: holdUntil(drop),
            collectedOn: drop.collectedOn,
            hasPhoto: drop.photoName != nil,
            fee: feeEstimate(drop)
        )
    }

    func pieceName(_ drop: Drop) -> String {
        piece(drop.pieceID)?.name ?? "Piece"
    }
}

enum CollectFlow {
    static func confirm(_ ids: [UUID], store: DataStore = .shared, present: (DialogConfig) -> Void, onDone: (() -> Void)? = nil) {
        let drops = ids.compactMap { store.drop($0) }.filter { !$0.isCollected }
        guard !drops.isEmpty else { return }
        let title = drops.count == 1 ? "Picked up \(store.pieceName(drops[0]))?" : "Picked up \(drops.count) pieces?"
        let shops = Set(drops.compactMap { store.shop($0.shopID)?.name })
        let fees = drops.compactMap { store.feeEstimate($0) }.reduce(0, +)
        var message = shops.count == 1 ? "From \(shops.first ?? "the shop"). The ticket comes off the rail and moves to Kept." : "The tickets come off the rail and move to Kept."
        if fees > 0 {
            message += " Storage so far: \(fees.money)."
        }
        present(DialogConfig(
            art: .elementSeal,
            title: title,
            message: message,
            tone: .success,
            confirmTitle: "Collected",
            cancelTitle: "Still there"
        ) {
            let collectedIDs = drops.map(\.id)
            store.collect(collectedIDs)
            SoundService.shared.play(.collected)
            HapticService.success()
            let text = drops.count == 1 ? "\(store.pieceName(drops[0])) is home" : "\(drops.count) pieces are home"
            DialogCenter.shared.toast(ToastConfig(symbol: "checkmark.seal.fill", message: text, actionTitle: "Undo") {
                collectedIDs.forEach { store.uncollect($0) }
            })
            onDone?()
        })
    }
}
