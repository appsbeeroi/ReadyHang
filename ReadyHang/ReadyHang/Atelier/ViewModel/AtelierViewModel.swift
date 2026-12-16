import SwiftUI
import Combine

final class AtelierViewModel: ObservableObject {
    @Published var path: [AppRoute] = []
    @Published var kindForm: KindFormRoute?
    @Published var toneEvent: SoundEvent?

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

    var kinds: [GarmentKind] {
        store.orderedKinds
    }

    var soundsOn: Bool {
        get { store.settings.soundsOn }
        set {
            store.updateSettings { $0.soundsOn = newValue }
            if newValue { SoundService.shared.play(.garlandSparkle) }
        }
    }

    var hapticsOn: Bool {
        get { store.settings.hapticsOn }
        set {
            store.updateSettings { $0.hapticsOn = newValue }
            HapticService.success()
        }
    }

    var remindHour: Int {
        get { store.settings.remindHour }
        set { store.updateSettings { $0.remindHour = newValue } }
    }

    var hourLine: String {
        "Pickup and storage reminders ring at \(remindHour):00"
    }

    var stats: String {
        "\(store.drops.count.plural("ticket")) · \(store.shops.count.plural("shop")) · \(store.pieces.count.plural("piece"))"
    }

    var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "ReadyHang \(short) (\(build))"
    }

    var footerNote: String {
        StarchTuning.atelierFooter
    }

    private var seasonDrops: [Drop] {
        let since = Date().adding(days: -90)
        return store.collectedDrops
            .filter { ($0.collectedOn ?? .distantPast) >= since }
            .sorted { ($0.collectedOn ?? .distantPast) > ($1.collectedOn ?? .distantPast) }
    }

    var seasonGoal: Int {
        max(1, StarchTuning.seasonRackGoal)
    }

    var seasonValue: Int {
        seasonDrops.count
    }

    var seasonProgress: Double {
        min(1, Double(seasonValue) / Double(seasonGoal))
    }

    var seasonLine: String {
        "\(seasonValue) of \(seasonGoal) pieces back home this season"
    }

    var recentPieces: [String] {
        seasonDrops.prefix(StarchTuning.slipPreviewDepth).map { store.pieceName($0) }
    }

    func tone(for event: SoundEvent) -> SoundTone {
        store.settings.tone(for: event)
    }

    func preview(_ event: SoundEvent) {
        SoundService.shared.preview(tone(for: event))
    }

    func chooseTone(_ event: SoundEvent) {
        toneEvent = event
    }

    func move(_ kind: GarmentKind, by offset: Int) {
        HapticService.select()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.moveKind(kind.id, by: offset)
        }
    }

    func canMove(_ kind: GarmentKind, by offset: Int) -> Bool {
        guard let index = kinds.firstIndex(where: { $0.id == kind.id }) else { return false }
        return kinds.indices.contains(index + offset)
    }

    func toggleHidden(_ kind: GarmentKind) {
        var updated = kind
        updated.isHidden.toggle()
        HapticService.select()
        withAnimation(.snappy) {
            store.saveKind(updated)
        }
    }

    func newKind() {
        kindForm = .new
    }

    func editKind(_ kind: GarmentKind) {
        kindForm = .edit(kind.id)
    }

    func openPrivacy() {
        HapticService.tap()
        path.append(.privacy)
    }

    func askErase() {
        dialogs.show(DialogConfig(
            art: .elementTicket,
            title: "Start with a clean rail?",
            message: "Every ticket, photo, shop, walk and note will be erased from this phone. This can’t be undone.",
            tone: .danger,
            confirmTitle: "Erase everything",
            cancelTitle: "Keep my data"
        ) { [weak self] in
            self?.store.eraseAll()
            SoundService.shared.play(.ticketTear)
            self?.dialogs.toast(ToastConfig(symbol: "sparkles", message: "Fresh and empty, ready for new tickets"))
        })
    }
}
