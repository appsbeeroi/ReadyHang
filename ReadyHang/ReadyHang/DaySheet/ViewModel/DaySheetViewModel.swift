import SwiftUI
import Combine

final class DaySheetViewModel: ObservableObject {
    @Published var dialog: DialogConfig?
    @Published var readyPick: IDRef?
    @Published var movePick: IDRef?
    @Published var walkSheet: IDRef?
    @Published var reminderForm: ReminderRoute?

    let day: Date
    private let store: DataStore
    private var bag = Set<AnyCancellable>()

    init(day: Date, store: DataStore = .shared) {
        self.day = day.dayStart
        self.store = store
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var title: String {
        day.weekdayDay
    }

    var readyCards: [TicketCardContent] {
        store.activeDrops.filter { $0.readyOn.isSameDay(as: day) }.map { store.card($0) }
    }

    var storageCards: [TicketCardContent] {
        store.activeDrops.filter { store.holdUntil($0).adding(days: 1).isSameDay(as: day) }.map { store.card($0) }
    }

    var walk: Walk? {
        store.walk(on: day)
    }

    var walkCards: [TicketCardContent] {
        guard let walk else { return [] }
        return walk.dropIDs.compactMap { store.drop($0) }.map { store.card($0) }
    }

    var candidates: Int {
        store.activeDrops.filter { $0.readyOn.dayStart <= day && store.walk(containing: $0.id) == nil }.count
    }

    var reminders: [DayReminder] {
        store.reminders(on: day)
    }

    var isQuiet: Bool {
        readyCards.isEmpty && storageCards.isEmpty && walk == nil && reminders.isEmpty
    }

    func readyInitial(_ id: UUID) -> Date {
        store.drop(id)?.readyOn ?? day
    }

    func readyMinimum(_ id: UUID) -> Date? {
        store.drop(id)?.droppedOn
    }

    func setReady(_ id: UUID, _ date: Date) {
        store.setReadyOn(id, date)
        HapticService.success()
    }

    func collect(_ id: UUID) {
        CollectFlow.confirm([id], store: store) { [weak self] config in
            self?.dialog = config
        }
    }

    func planWalk() {
        if let walk, !walk.isClosed {
            walkSheet = IDRef(id: walk.id)
            return
        }
        let ids = store.activeDrops.filter { $0.readyOn.dayStart <= day }.map(\.id)
        guard !ids.isEmpty else { return }
        walkSheet = IDRef(id: store.planWalk(on: day, dropIDs: ids))
        HapticService.success()
    }

    func addToWalk(_ id: UUID) {
        store.planWalk(on: day, dropIDs: [id])
        HapticService.select()
    }

    func isInWalk(_ id: UUID) -> Bool {
        walk?.dropIDs.contains(id) ?? false
    }

    func removeFromWalk(_ id: UUID) {
        store.removeFromWalk(id)
        HapticService.tap()
    }

    func move(_ id: UUID, to date: Date) {
        store.planWalk(on: date, dropIDs: [id])
        HapticService.success()
        DialogCenter.shared.toast(ToastConfig(symbol: "arrow.right.circle", message: "Moved to the walk on \(date.shortDay)"))
    }

    func toggleReminder(_ id: UUID) {
        HapticService.select()
        store.toggleReminder(id)
    }
}
