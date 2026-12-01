import SwiftUI
import Combine

final class KindFormViewModel: ObservableObject {
    @Published var name = ""
    @Published var thread: ThreadColor = .berry
    @Published var isHidden = false
    @Published var dialog: DialogConfig?
    @Published private(set) var shouldClose = false

    private let store: DataStore
    private var editing: GarmentKind?

    init(route: KindFormRoute, store: DataStore = .shared) {
        self.store = store
        if case .edit(let id) = route, let kind = store.kind(id) {
            editing = kind
            name = kind.name
            thread = kind.thread
            isHidden = kind.isHidden
        } else {
            let used = Set(store.kinds.map(\.thread))
            thread = ThreadColor.allCases.first { !used.contains($0) } ?? .berry
        }
    }

    var title: String {
        editing == nil ? "New type" : "Edit type"
    }

    var isEditing: Bool {
        editing != nil
    }

    var canSave: Bool {
        !name.trimmed.isEmpty
    }

    var usageLine: String? {
        guard let editing else { return nil }
        let count = store.pieces.filter { $0.kindID == editing.id }.count
        return count == 0 ? "Not used by any piece yet" : "Used by \(count.plural("piece"))"
    }

    func pick(_ color: ThreadColor) {
        HapticService.select()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            thread = color
        }
    }

    func save() {
        guard canSave else { return }
        var kind = editing ?? GarmentKind(name: name.trimmed, thread: thread, order: 0)
        kind.name = name.trimmed
        kind.thread = thread
        kind.isHidden = isHidden
        store.saveKind(kind)
        SoundService.shared.play(.ribbonPop)
        HapticService.success()
        shouldClose = true
    }

    func askDelete() {
        guard let editing else { return }
        if store.isKindUsed(editing.id) {
            dialog = DialogConfig(
                art: .elementSpool,
                title: "This type is in use",
                message: "Some pieces still wear this thread. Hide the type instead, so it stops showing up in new drops.",
                confirmTitle: "Hide it",
                cancelTitle: "Cancel"
            ) { [weak self] in
                self?.isHidden = true
                self?.save()
            }
            return
        }
        dialog = DialogConfig(
            art: .elementSpool,
            title: "Delete \(editing.name)?",
            message: "The type leaves your list for good.",
            tone: .danger,
            confirmTitle: "Delete type",
            cancelTitle: "Keep it"
        ) { [weak self] in
            self?.store.deleteKind(editing.id)
            SoundService.shared.play(.ticketTear)
            self?.shouldClose = true
        }
    }
}
