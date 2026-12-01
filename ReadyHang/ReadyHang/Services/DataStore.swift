import Foundation
import Combine

final class DataStore: ObservableObject {
    static let shared = DataStore()

    @Published private(set) var shops: [Shop] = []
    @Published private(set) var kinds: [GarmentKind] = []
    @Published private(set) var pieces: [Piece] = []
    @Published private(set) var drops: [Drop] = []
    @Published private(set) var walks: [Walk] = []
    @Published private(set) var reminders: [DayReminder] = []
    @Published private(set) var settings = AppSettings()
    @Published private(set) var isLoaded = false

    private struct Snapshot: Codable {
        var shops: [Shop]
        var kinds: [GarmentKind]
        var pieces: [Piece]
        var drops: [Drop]
        var walks: [Walk]
        var reminders: [DayReminder]
        var settings: AppSettings
    }

    private let fileURL: URL

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ReadyHang", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        fileURL = base.appendingPathComponent("hangbook.json")
    }

    func load() {
        guard !isLoaded else { return }
        if let data = try? Data(contentsOf: fileURL),
           let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) {
            shops = snapshot.shops
            kinds = snapshot.kinds
            pieces = snapshot.pieces
            drops = snapshot.drops
            walks = snapshot.walks
            reminders = snapshot.reminders
            settings = snapshot.settings
        } else {
            kinds = GarmentKind.starters
        }
        isLoaded = true
    }

    private func commit() {
        let snapshot = Snapshot(shops: shops, kinds: kinds, pieces: pieces, drops: drops, walks: walks, reminders: reminders, settings: settings)
        if let data = try? JSONEncoder().encode(snapshot) {
            try? data.write(to: fileURL, options: .atomic)
        }
        ReminderScheduler.shared.refresh(store: self)
    }

    func shop(_ id: UUID?) -> Shop? {
        guard let id else { return nil }
        return shops.first { $0.id == id }
    }

    func kind(_ id: UUID?) -> GarmentKind? {
        guard let id else { return nil }
        return kinds.first { $0.id == id }
    }

    func piece(_ id: UUID?) -> Piece? {
        guard let id else { return nil }
        return pieces.first { $0.id == id }
    }

    func drop(_ id: UUID?) -> Drop? {
        guard let id else { return nil }
        return drops.first { $0.id == id }
    }

    func walk(_ id: UUID?) -> Walk? {
        guard let id else { return nil }
        return walks.first { $0.id == id }
    }

    var visibleKinds: [GarmentKind] {
        kinds.filter { !$0.isHidden }.sorted { $0.order < $1.order }
    }

    var orderedKinds: [GarmentKind] {
        kinds.sorted { $0.order < $1.order }
    }

    var activeShops: [Shop] {
        shops.filter { !$0.isArchived }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var activeDrops: [Drop] {
        drops.filter { !$0.isCollected }
    }

    var collectedDrops: [Drop] {
        drops.filter { $0.isCollected }
    }

    func holdUntil(_ drop: Drop) -> Date {
        if let custom = drop.holdUntil { return custom.dayStart }
        let days = shop(drop.shopID)?.holdDays ?? 30
        return drop.readyOn.dayStart.adding(days: days)
    }

    func status(_ drop: Drop, today: Date = Date()) -> DropStatus {
        if drop.isCollected { return .collected }
        let day = today.dayStart
        if day > holdUntil(drop) { return .storage }
        if day >= drop.readyOn.dayStart { return .ready }
        return .inWork
    }

    func feeDays(_ drop: Drop, today: Date = Date()) -> Int {
        max(0, holdUntil(drop).days(until: today))
    }

    func feeEstimate(_ drop: Drop) -> Double? {
        guard let fee = shop(drop.shopID)?.feePerDay, fee > 0 else { return nil }
        let days = feeDays(drop)
        return days > 0 ? Double(days) * fee : nil
    }

    func drops(of shopID: UUID) -> [Drop] {
        drops.filter { $0.shopID == shopID }
    }

    func drops(ofPiece pieceID: UUID) -> [Drop] {
        drops.filter { $0.pieceID == pieceID }.sorted { $0.droppedOn > $1.droppedOn }
    }

    func walk(on day: Date) -> Walk? {
        walks.first { $0.day.isSameDay(as: day) && !$0.isClosed } ?? walks.first { $0.day.isSameDay(as: day) }
    }

    func walk(containing dropID: UUID) -> Walk? {
        walks.first { !$0.isClosed && $0.dropIDs.contains(dropID) }
    }

    func saveShop(_ shop: Shop) {
        if let index = shops.firstIndex(where: { $0.id == shop.id }) {
            shops[index] = shop
        } else {
            shops.append(shop)
        }
        commit()
    }

    func setArchived(_ shopID: UUID, _ archived: Bool) {
        guard let index = shops.firstIndex(where: { $0.id == shopID }) else { return }
        shops[index].isArchived = archived
        commit()
    }

    func saveKind(_ kind: GarmentKind) {
        if let index = kinds.firstIndex(where: { $0.id == kind.id }) {
            kinds[index] = kind
        } else {
            var fresh = kind
            fresh.order = (kinds.map(\.order).max() ?? -1) + 1
            kinds.append(fresh)
        }
        commit()
    }

    func moveKind(_ id: UUID, by offset: Int) {
        var ordered = orderedKinds
        guard let index = ordered.firstIndex(where: { $0.id == id }) else { return }
        let target = index + offset
        guard ordered.indices.contains(target) else { return }
        ordered.swapAt(index, target)
        for (order, item) in ordered.enumerated() {
            if let position = kinds.firstIndex(where: { $0.id == item.id }) {
                kinds[position].order = order
            }
        }
        commit()
    }

    func isKindUsed(_ id: UUID) -> Bool {
        pieces.contains { $0.kindID == id }
    }

    func deleteKind(_ id: UUID) {
        kinds.removeAll { $0.id == id }
        commit()
    }

    func resolvePiece(named name: String, kindID: UUID?) -> UUID {
        let clean = name.trimmed
        if let index = pieces.firstIndex(where: { !$0.isRetired && $0.name.caseInsensitiveCompare(clean) == .orderedSame }) {
            if let kindID {
                pieces[index].kindID = kindID
            }
            return pieces[index].id
        }
        let piece = Piece(name: clean, kindID: kindID)
        pieces.append(piece)
        return piece.id
    }

    func savePiece(_ piece: Piece) {
        if let index = pieces.firstIndex(where: { $0.id == piece.id }) {
            pieces[index] = piece
        } else {
            pieces.append(piece)
        }
        commit()
    }

    func addNote(_ text: String, to pieceID: UUID) {
        guard let index = pieces.firstIndex(where: { $0.id == pieceID }), !text.trimmed.isEmpty else { return }
        pieces[index].notes.insert(PieceNote(text: text.trimmed), at: 0)
        commit()
    }

    func deleteNote(_ noteID: UUID, from pieceID: UUID) {
        guard let index = pieces.firstIndex(where: { $0.id == pieceID }) else { return }
        pieces[index].notes.removeAll { $0.id == noteID }
        commit()
    }

    func saveDrop(_ drop: Drop) {
        if let index = drops.firstIndex(where: { $0.id == drop.id }) {
            drops[index] = drop
        } else {
            drops.append(drop)
        }
        commit()
    }

    func deleteDrop(_ id: UUID) {
        if let name = drop(id)?.photoName {
            PhotoStore.shared.delete(name)
        }
        drops.removeAll { $0.id == id }
        for index in walks.indices {
            walks[index].dropIDs.removeAll { $0 == id }
            walks[index].checkedIDs.remove(id)
        }
        walks.removeAll { $0.dropIDs.isEmpty && !$0.isClosed }
        commit()
    }

    func collect(_ ids: [UUID], on date: Date = Date()) {
        for id in ids {
            if let index = drops.firstIndex(where: { $0.id == id }) {
                drops[index].collectedOn = date
            }
        }
        commit()
    }

    func uncollect(_ id: UUID) {
        guard let index = drops.firstIndex(where: { $0.id == id }) else { return }
        drops[index].collectedOn = nil
        commit()
    }

    func setReadyOn(_ id: UUID, _ date: Date) {
        guard let index = drops.firstIndex(where: { $0.id == id }) else { return }
        drops[index].readyOn = date.dayStart
        if let hold = drops[index].holdUntil, hold < date.dayStart {
            drops[index].holdUntil = nil
        }
        commit()
    }

    func setHoldUntil(_ id: UUID, _ date: Date?) {
        guard let index = drops.firstIndex(where: { $0.id == id }) else { return }
        drops[index].holdUntil = date?.dayStart
        commit()
    }

    func setPrice(_ id: UUID, _ price: Double?) {
        guard let index = drops.firstIndex(where: { $0.id == id }) else { return }
        drops[index].price = price
        commit()
    }

    func setPhoto(_ id: UUID, _ name: String?) {
        guard let index = drops.firstIndex(where: { $0.id == id }) else { return }
        if let old = drops[index].photoName, old != name {
            PhotoStore.shared.delete(old)
        }
        drops[index].photoName = name
        commit()
    }

    @discardableResult
    func planWalk(on day: Date, dropIDs: [UUID]) -> UUID {
        let clean = dropIDs.filter { id in drop(id).map { !$0.isCollected } ?? false }
        for index in walks.indices where !walks[index].isClosed && !walks[index].day.isSameDay(as: day) {
            walks[index].dropIDs.removeAll { clean.contains($0) }
            walks[index].checkedIDs.subtract(clean)
        }
        walks.removeAll { $0.dropIDs.isEmpty && !$0.isClosed }
        let walkID: UUID
        if let index = walks.firstIndex(where: { $0.day.isSameDay(as: day) && !$0.isClosed }) {
            for id in clean where !walks[index].dropIDs.contains(id) {
                walks[index].dropIDs.append(id)
            }
            walks[index].shopOrder = mergedOrder(walks[index].shopOrder, for: walks[index].dropIDs)
            walkID = walks[index].id
        } else {
            let walk = Walk(day: day.dayStart, shopOrder: mergedOrder([], for: clean), dropIDs: clean)
            walks.append(walk)
            walkID = walk.id
        }
        commit()
        return walkID
    }

    private func mergedOrder(_ current: [UUID], for dropIDs: [UUID]) -> [UUID] {
        var order = current
        for id in dropIDs {
            if let shopID = drop(id)?.shopID, !order.contains(shopID) {
                order.append(shopID)
            }
        }
        let needed = Set(dropIDs.compactMap { drop($0)?.shopID })
        return order.filter { needed.contains($0) }
    }

    func removeFromWalk(_ dropID: UUID) {
        for index in walks.indices where !walks[index].isClosed {
            walks[index].dropIDs.removeAll { $0 == dropID }
            walks[index].checkedIDs.remove(dropID)
            walks[index].shopOrder = mergedOrder(walks[index].shopOrder, for: walks[index].dropIDs)
        }
        walks.removeAll { $0.dropIDs.isEmpty && !$0.isClosed }
        commit()
    }

    func toggleCheck(_ dropID: UUID, in walkID: UUID) {
        guard let index = walks.firstIndex(where: { $0.id == walkID }) else { return }
        if walks[index].checkedIDs.contains(dropID) {
            walks[index].checkedIDs.remove(dropID)
        } else {
            walks[index].checkedIDs.insert(dropID)
        }
        commit()
    }

    func moveShop(_ shopID: UUID, by offset: Int, in walkID: UUID) {
        guard let index = walks.firstIndex(where: { $0.id == walkID }),
              let position = walks[index].shopOrder.firstIndex(of: shopID) else { return }
        let target = position + offset
        guard walks[index].shopOrder.indices.contains(target) else { return }
        walks[index].shopOrder.swapAt(position, target)
        commit()
    }

    func closeWalk(_ walkID: UUID) {
        guard let index = walks.firstIndex(where: { $0.id == walkID }) else { return }
        let checked = walks[index].dropIDs.filter { walks[index].checkedIDs.contains($0) }
        let left = walks[index].dropIDs.filter { !walks[index].checkedIDs.contains($0) }
        let now = Date()
        for id in checked {
            if let position = drops.firstIndex(where: { $0.id == id }) {
                drops[position].collectedOn = now
            }
        }
        walks[index].dropIDs = checked
        walks[index].closedOn = now
        if !left.isEmpty {
            walks[index].shopOrder = mergedOrder(walks[index].shopOrder, for: checked)
        }
        commit()
    }

    func deleteWalk(_ walkID: UUID) {
        walks.removeAll { $0.id == walkID }
        commit()
    }

    func saveReminder(_ reminder: DayReminder) {
        if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[index] = reminder
        } else {
            reminders.append(reminder)
        }
        commit()
    }

    func toggleReminder(_ id: UUID) {
        guard let index = reminders.firstIndex(where: { $0.id == id }) else { return }
        reminders[index].isDone.toggle()
        commit()
    }

    func deleteReminder(_ id: UUID) {
        reminders.removeAll { $0.id == id }
        commit()
    }

    func reminders(on day: Date) -> [DayReminder] {
        reminders.filter { $0.day.isSameDay(as: day) }
    }

    func updateSettings(_ change: (inout AppSettings) -> Void) {
        change(&settings)
        commit()
    }

    func eraseAll() {
        for drop in drops {
            if let name = drop.photoName {
                PhotoStore.shared.delete(name)
            }
        }
        let keepOnboarding = settings.onboardingDone
        shops = []
        pieces = []
        drops = []
        walks = []
        reminders = []
        kinds = GarmentKind.starters
        settings = AppSettings()
        settings.onboardingDone = keepOnboarding
        commit()
    }
}
