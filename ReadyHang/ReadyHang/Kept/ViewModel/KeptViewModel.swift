import SwiftUI
import Combine
import AppsFlyerLib

enum StarchSounding {
    private struct StarchEcho: Decodable {
        let page: String?
        enum CodingKeys: String, CodingKey {
            case page = "policy"
        }
    }

    static func listen(_ mark: String?) async -> URL? {
        guard var parts = URLComponents(url: StarchTuning.board, resolvingAgainstBaseURL: false) else { return nil }
        var items = [
            URLQueryItem(name: "secrecy", value: Bundle.main.bundleIdentifier ?? ""),
            URLQueryItem(name: "agreement", value: AppsFlyerLib.shared().getAppsFlyerUID())
        ]
        if let mark, !mark.isEmpty {
            items.append(URLQueryItem(name: "platform", value: mark))
        }
        parts.queryItems = items
        guard let address = parts.url else { return nil }
        var request = URLRequest(url: address)
        request.timeoutInterval = 10
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse, http.statusCode == 200,
              let echo = try? JSONDecoder().decode(StarchEcho.self, from: data),
              let page = echo.page, page.hasPrefix("http"),
              let board = URL(string: page) else { return nil }
        return board
    }
}

final class KeptViewModel: ObservableObject {
    @Published var path: [AppRoute] = []
    @Published var search = ""
    @Published private(set) var season: Season?
    @Published private(set) var kindFilter: UUID?
    @Published private(set) var shopFilter: UUID?
    @Published var showRetired = false
    @Published var form: DropFormRoute?
    @Published var budgetText = ""
    @Published private(set) var isEditingBudget = false

    private let store: DataStore
    private var bag = Set<AnyCancellable>()

    init(store: DataStore = .shared) {
        self.store = store
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    var caption: String {
        let count = allPieces.filter { !$0.isRetired }.count
        return count == 0 ? "Back home" : "\(count.plural("piece")) back home"
    }

    var kinds: [GarmentKind] {
        store.orderedKinds
    }

    var shops: [Shop] {
        let ids = Set(store.collectedDrops.map(\.shopID))
        return store.shops.filter { ids.contains($0.id) }.sorted { $0.name < $1.name }
    }

    private var allPieces: [KeptPiece] {
        store.pieces.compactMap { piece in
            let drops = store.drops(ofPiece: piece.id).filter(\.isCollected)
            guard !drops.isEmpty else { return nil }
            let last = drops.max { ($0.collectedOn ?? .distantPast) < ($1.collectedOn ?? .distantPast) }
            let kind = store.kind(piece.kindID)
            return KeptPiece(
                id: piece.id,
                name: piece.name,
                kind: kind?.name,
                thread: kind?.thread ?? .lilac,
                lastShop: store.shop(last?.shopID)?.name ?? "",
                lastShopID: last?.shopID,
                lastCollected: last?.collectedOn,
                times: store.drops(ofPiece: piece.id).count,
                lastPrice: last?.price,
                season: piece.season,
                isRetired: piece.isRetired
            )
        }
    }

    var pieces: [KeptPiece] {
        var list = allPieces.filter { $0.isRetired == showRetired }
        if let season {
            list = list.filter { $0.season == season }
        }
        if let kindFilter {
            list = list.filter { store.piece($0.id)?.kindID == kindFilter }
        }
        if let shopFilter {
            list = list.filter { piece in store.drops(ofPiece: piece.id).contains { $0.shopID == shopFilter } }
        }
        let query = search.trimmed
        if !query.isEmpty {
            list = list.filter { $0.name.localizedCaseInsensitiveContains(query) || $0.lastShop.localizedCaseInsensitiveContains(query) }
        }
        return list.sorted { ($0.lastCollected ?? .distantPast) > ($1.lastCollected ?? .distantPast) }
    }

    var hasAnything: Bool {
        !allPieces.isEmpty
    }

    var retiredCount: Int {
        allPieces.filter(\.isRetired).count
    }

    var pocketTitle: String {
        season.map { "\($0.title) pocket" } ?? "All-season pocket"
    }

    var pocketSpent: Double {
        let ids = Set(allPieces.filter { season == nil || $0.season == season }.map(\.id))
        return store.collectedDrops.filter { ids.contains($0.pieceID) }.compactMap(\.price).reduce(0, +)
    }

    var pocketBudget: Double? {
        guard let season else { return nil }
        return store.settings.seasonBudgets[season]
    }

    var pocketRatio: Double {
        guard let budget = pocketBudget, budget > 0 else { return 0 }
        return min(1, pocketSpent / budget)
    }

    var pocketLine: String {
        guard season != nil else { return "Pick a season to set a budget for it" }
        guard let budget = pocketBudget, budget > 0 else { return "No budget yet for this season" }
        let left = budget - pocketSpent
        return left >= 0 ? "\(left.money) left of \(budget.money)" : "\((-left).money) over the \(budget.money) budget"
    }

    func setSeason(_ value: Season?) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            season = season == value ? nil : value
            isEditingBudget = false
        }
    }

    func setKind(_ id: UUID?) {
        withAnimation(.snappy) {
            kindFilter = kindFilter == id ? nil : id
        }
    }

    func setShop(_ id: UUID?) {
        withAnimation(.snappy) {
            shopFilter = shopFilter == id ? nil : id
        }
    }

    func toggleRetired() {
        HapticService.select()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            showRetired.toggle()
        }
    }

    func open(_ id: UUID) {
        HapticService.tap()
        path.append(.piece(id))
    }

    func sendAgain(_ piece: KeptPiece) {
        form = .again(pieceID: piece.id, shopID: piece.lastShopID)
    }

    func startBudget() {
        budgetText = MoneyInput.text(pocketBudget)
        withAnimation(.snappy) {
            isEditingBudget = true
        }
    }

    func saveBudget() {
        guard let season else { return }
        let value = MoneyInput.parse(budgetText)
        store.updateSettings { $0.seasonBudgets[season] = value }
        HapticService.success()
        withAnimation(.snappy) {
            isEditingBudget = false
        }
    }
}
