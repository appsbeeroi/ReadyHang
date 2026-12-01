import SwiftUI

struct KeptView: View {
    @StateObject private var viewModel = KeptViewModel()

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            VStack(spacing: 0) {
                header
                seasons
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if viewModel.hasAnything {
                            filters
                            grid
                            pocket
                        } else {
                            emptyState
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.immediately)
            }
            .background(ScreenBackground())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AppRoute.self) { route in
                RouteDestination(route: route)
            }
        }
        .sheet(item: $viewModel.form) { route in
            DropFormView(route: route)
        }
    }

    private var header: some View {
        ScreenHeader(title: "Kept", caption: viewModel.caption)
    }

    private var seasons: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ChipButton(title: "All", symbol: "square.grid.2x2", isOn: viewModel.season == nil) {
                    viewModel.setSeason(nil)
                }
                ForEach(Season.allCases) { season in
                    ChipButton(title: season.title, symbol: season.symbol, isOn: viewModel.season == season) {
                        viewModel.setSeason(season)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.hidden)
        .padding(.bottom, 10)
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 12) {
            SearchField(text: $viewModel.search, placeholder: "Find a piece")
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(viewModel.kinds) { kind in
                        ChipButton(title: kind.name, dot: kind.thread.color, isOn: viewModel.kindFilter == kind.id) {
                            viewModel.setKind(kind.id)
                        }
                    }
                    ForEach(viewModel.shops) { shop in
                        ChipButton(title: shop.name, symbol: shop.kind.symbol, isOn: viewModel.shopFilter == shop.id) {
                            viewModel.setShop(shop.id)
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
            if viewModel.retiredCount > 0 {
                Toggle(isOn: Binding(get: { viewModel.showRetired }, set: { _ in viewModel.toggleRetired() })) {
                    Text("Show retired pieces · \(viewModel.retiredCount)")
                        .font(.nunito(15, .bold))
                        .foregroundStyle(Color.mist)
                }
                .toggleStyle(BaubleToggleStyle())
            }
        }
    }

    @ViewBuilder
    private var grid: some View {
        if viewModel.pieces.isEmpty {
            EmptyStateView(art: .elementSnowflake, title: "Nothing in this pocket", message: "No pieces match these filters yet.")
        } else {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(viewModel.pieces) { piece in
                    Button {
                        viewModel.open(piece.id)
                    } label: {
                        tagCard(piece)
                    }
                    .buttonStyle(PressStyle())
                    .contextMenu {
                        Button {
                            viewModel.sendAgain(piece)
                        } label: {
                            Label("Send again", systemImage: "arrow.triangle.2.circlepath")
                        }
                        Button {
                            viewModel.open(piece.id)
                        } label: {
                            Label("Open history", systemImage: "clock")
                        }
                    }
                }
            }
        }
    }

    private func tagCard(_ piece: KeptPiece) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if let season = piece.season {
                    Label(season.title, systemImage: season.symbol)
                        .font(.nunito(11, .heavy))
                        .foregroundStyle(Color.grape)
                } else {
                    Text(piece.kind?.uppercased() ?? "PIECE")
                        .font(.nunito(11, .heavy))
                        .tracking(1)
                        .foregroundStyle(Color.plumLine)
                }
                Spacer(minLength: 0)
            }
            Text(piece.name)
                .font(.fredoka(19, .bold))
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(piece.lastShop)
                .font(.nunito(13, .bold))
                .foregroundStyle(Color.ink.opacity(0.6))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("×\(piece.times)")
                        .font(.fredoka(20, .bold))
                        .foregroundStyle(Color.berryDeep)
                    Text(piece.lastCollected?.shortDay ?? "")
                        .font(.nunito(11, .heavy))
                        .foregroundStyle(Color.ink.opacity(0.5))
                }
                Spacer(minLength: 0)
                if let price = piece.lastPrice {
                    Text(price.money)
                        .font(.nunito(13, .heavy))
                        .foregroundStyle(Color.ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.gold.opacity(0.35)))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 40)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity, minHeight: 210, alignment: .topLeading)
        .background(
            TagShape(radius: 18, cut: 24)
                .fill(Palette.paper)
        )
        .overlay(alignment: .top) {
            Capsule()
                .fill(piece.thread.color)
                .frame(width: 40, height: 4)
                .padding(.top, 30)
        }
        .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Palette.gold)
                .frame(width: 2, height: 22)
                .offset(y: -6)
        }
    }

    private var pocket: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(.elementBauble)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 58)
                VStack(alignment: .leading, spacing: 3) {
                    Text(viewModel.pocketTitle.uppercased())
                        .font(.nunito(11, .heavy))
                        .tracking(1.4)
                        .foregroundStyle(Color.gold)
                    Text(viewModel.pocketSpent.money)
                        .font(.fredoka(30, .bold))
                        .foregroundStyle(Color.cream)
                        .contentTransition(.numericText())
                    Text(viewModel.pocketLine)
                        .font(.nunito(14, .bold))
                        .foregroundStyle(Color.mist)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            if viewModel.pocketBudget != nil {
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.plumNight.opacity(0.6))
                        Capsule()
                            .fill(viewModel.pocketRatio >= 1 ? AnyShapeStyle(Color.cherry) : AnyShapeStyle(Palette.candy))
                            .frame(width: max(10, proxy.size.width * viewModel.pocketRatio))
                    }
                }
                .frame(height: 10)
            }
            if viewModel.season != nil {
                if viewModel.isEditingBudget {
                    HStack(spacing: 10) {
                        CandyTextField(placeholder: "Season budget", text: $viewModel.budgetText, keyboard: .decimalPad, symbol: "banknote")
                        Button(action: viewModel.saveBudget) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 17, weight: .heavy))
                                .foregroundStyle(Color.cream)
                                .frame(width: 52, height: 52)
                                .background(Circle().fill(Palette.candy))
                        }
                        .buttonStyle(PressStyle(scale: 0.88))
                    }
                } else {
                    InlineAction(title: viewModel.pocketBudget == nil ? "Set a budget" : "Change budget", symbol: "pencil", action: viewModel.startBudget)
                }
            }
        }
        .glassCard(radius: 26)
    }

    private var emptyState: some View {
        EmptyStateView(
            art: .elementSeal,
            title: "Nothing collected yet",
            message: "When you mark a ticket as collected, the piece lands here with its whole cleaning history."
        )
        .padding(.top, 30)
    }
}
