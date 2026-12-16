import SwiftUI
import Combine
import AppTrackingTransparency
import AdSupport

enum PressConsent {
    static func mark() async -> String? {
        await waitForActiveScene()
        var attempt = 0
        while attempt < 3 {
            attempt += 1
            let status = await ATTrackingManager.requestTrackingAuthorization()
            if status == .notDetermined {
                try? await Task.sleep(for: .milliseconds(400))
                continue
            }
            guard status == .authorized else { return nil }
            let value = ASIdentifierManager.shared().advertisingIdentifier.uuidString
            if value == "00000000-0000-0000-0000-000000000000" { return nil }
            return value
        }
        return nil
    }

    private static func waitForActiveScene() async {
        for _ in 0..<80 {
            let active = UIApplication.shared.connectedScenes.contains { $0.activationState == .foregroundActive }
            if active { return }
            try? await Task.sleep(for: .milliseconds(100))
        }
    }
}

final class DaysViewModel: ObservableObject {
    @Published private(set) var month = Date().monthStart
    @Published private(set) var selected = Date().dayStart
    @Published var daySheet: DayRef?
    @Published var walkSheet: IDRef?
    @Published var reminderForm: ReminderRoute?
    @Published private(set) var monthShift: CGFloat = 0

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

    var monthTitle: String {
        month.monthTitle
    }

    var caption: String {
        let walks = store.walks.filter { !$0.isClosed && Calendar.app.isDate($0.day, equalTo: month, toGranularity: .month) }.count
        let year = month.yearTitle
        return walks == 0 ? "Days · \(year)" : "\(walks.plural("walk")) planned · \(year)"
    }

    var isCurrentMonth: Bool {
        Calendar.app.isDate(month, equalTo: Date(), toGranularity: .month)
    }

    func marks(_ day: Date) -> DayMarks {
        let active = store.activeDrops
        return DayMarks(
            ready: active.filter { $0.readyOn.isSameDay(as: day) }.count,
            storageStarts: active.contains { store.holdUntil($0).adding(days: 1).isSameDay(as: day) },
            walk: store.walk(on: day).map { !$0.isClosed } ?? false,
            reminders: store.reminders(on: day).filter { !$0.isDone }.count
        )
    }

    var selectedTitle: String {
        selected.longDay
    }

    var selectedBadge: String {
        if selected.isSameDay(as: Date()) { return "Today" }
        let diff = Date().days(until: selected)
        if diff == 1 { return "Tomorrow" }
        if diff > 1 { return "In \(diff) days" }
        return "\((-diff).plural("day")) ago"
    }

    var readyLines: [DayLine] {
        store.activeDrops.filter { $0.readyOn.isSameDay(as: selected) }.map(line)
    }

    var storageLines: [DayLine] {
        store.activeDrops.filter { store.holdUntil($0).adding(days: 1).isSameDay(as: selected) }.map(line)
    }

    var selectedWalk: Walk? {
        store.walk(on: selected)
    }

    var walkSummary: String? {
        guard let walk = selectedWalk else { return nil }
        if walk.isClosed { return "Walk closed · \(walk.dropIDs.count.plural("piece"))" }
        let shops = walk.shopOrder.count
        return "\(walk.dropIDs.count.plural("piece")) at \(shops.plural("shop")) · \(walk.checkedIDs.count) ticked"
    }

    var reminders: [DayReminder] {
        store.reminders(on: selected)
    }

    var waitingByThen: Int {
        store.activeDrops.filter { $0.readyOn.dayStart <= selected.dayStart }.count
    }

    var upcoming: [PickupGroup] {
        let today = Date().dayStart
        let drops = store.activeDrops.filter { $0.readyOn.dayStart >= today }.sorted { $0.readyOn < $1.readyOn }
        let grouped = Dictionary(grouping: drops) { $0.readyOn.dayStart }
        return grouped.keys.sorted().prefix(5).map { day in
            PickupGroup(id: day, lines: (grouped[day] ?? []).map(line))
        }
    }

    private func line(_ drop: Drop) -> DayLine {
        let kind = store.kind(store.piece(drop.pieceID)?.kindID)
        return DayLine(
            id: drop.id,
            piece: store.pieceName(drop),
            shop: store.shop(drop.shopID)?.name ?? "",
            thread: kind?.thread ?? .lilac,
            status: store.status(drop)
        )
    }

    func shiftMonth(_ delta: Int) {
        HapticService.select()
        monthShift = CGFloat(delta)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            month = month.adding(months: delta)
        }
    }

    func goToday() {
        HapticService.select()
        monthShift = month > Date() ? -1 : 1
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            month = Date().monthStart
            selected = Date().dayStart
        }
    }

    func select(_ day: Date) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            selected = day.dayStart
        }
    }

    func pick(_ group: PickupGroup) {
        monthShift = group.id > month ? 1 : -1
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            month = group.id.monthStart
            selected = group.id
        }
    }

    func openDay() {
        daySheet = DayRef(day: selected)
    }

    func planWalk() {
        if let walk = selectedWalk, !walk.isClosed {
            walkSheet = IDRef(id: walk.id)
            return
        }
        let ids = store.activeDrops.filter { $0.readyOn.dayStart <= selected.dayStart }.map(\.id)
        guard !ids.isEmpty else {
            dialogs.toast(ToastConfig(symbol: "snowflake", message: "Nothing is ready by \(selected.shortDay)"))
            return
        }
        let id = store.planWalk(on: selected, dropIDs: ids)
        HapticService.success()
        walkSheet = IDRef(id: id)
    }

    func addReminder() {
        reminderForm = .new(selected)
    }

    func editReminder(_ id: UUID) {
        reminderForm = .edit(id)
    }

    func toggleReminder(_ id: UUID) {
        HapticService.select()
        store.toggleReminder(id)
    }
}
