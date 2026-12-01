import SwiftUI

struct ShopsView: View {
    @StateObject private var viewModel = ShopsViewModel()

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            VStack(spacing: 0) {
                header
                ScrollView {
                    LazyVStack(spacing: 16) {
                        if viewModel.isEmpty {
                            emptyState
                        } else {
                            controls
                            list
                            archivedBlock
                        }
                    }
                    .padding(.horizontal, 20)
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
            ShopFormView(route: route)
        }
    }

    private var header: some View {
        ScreenHeader(title: "Shops", caption: viewModel.caption) {
            AddBubble(action: viewModel.newShop)
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            SearchField(text: $viewModel.search, placeholder: "Search shops or stamps")
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(ShopSort.allCases) { item in
                        ChipButton(title: item.title, isOn: viewModel.sort == item) {
                            viewModel.setSort(item)
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    @ViewBuilder
    private var list: some View {
        if viewModel.cards.isEmpty {
            EmptyStateView(art: .elementSnowflake, title: "No matches", message: "Nothing fits this search. Try a shorter word.")
        } else {
            ForEach(viewModel.cards) { card in
                Button {
                    viewModel.open(card.id)
                } label: {
                    ShopSignCard(card: card)
                }
                .buttonStyle(PressStyle())
            }
        }
    }

    @ViewBuilder
    private var archivedBlock: some View {
        if !viewModel.archived.isEmpty {
            VStack(spacing: 12) {
                Button(action: viewModel.toggleArchived) {
                    HStack {
                        SectionTitle("Archived · \(viewModel.archived.count)")
                        Image(systemName: viewModel.showArchived ? "chevron.up" : "chevron.down")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(Color.mist)
                    }
                }
                .buttonStyle(PressStyle())
                if viewModel.showArchived {
                    ForEach(viewModel.archived) { card in
                        Button {
                            viewModel.open(card.id)
                        } label: {
                            ShopSignCard(card: card)
                                .opacity(0.6)
                        }
                        .buttonStyle(PressStyle())
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
            }
            .padding(.top, 8)
        }
    }

    private var emptyState: some View {
        EmptyStateView(
            art: .elementHanger,
            title: "No shops yet",
            message: "Add the cleaner around the corner or your tailor. Each one keeps its own promise and storage rule.",
            actionTitle: "Add a shop",
            action: viewModel.newShop
        )
        .padding(.top, 30)
    }
}

struct ShopSignCard: View {
    let card: ShopCard

    var body: some View {
        VStack(spacing: 0) {
            AwningStripes(colors: card.kind == .tailor ? [.grape, .cream] : [.berry, .cream], count: 11)
                .frame(height: 30)
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: card.kind.symbol)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.ink)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Palette.gold))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(card.name)
                            .font(.fredoka(22, .bold))
                            .foregroundStyle(Color.cream)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(card.kind.title)
                            .font(.nunito(13, .heavy))
                            .foregroundStyle(Color.mist)
                    }
                    Spacer(minLength: 6)
                    if card.ready > 0 {
                        Text("\(card.ready) ready")
                            .font(.nunito(12, .heavy))
                            .foregroundStyle(Color.ink)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.gold))
                    }
                }
                if !card.stamp.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "seal")
                            .font(.system(size: 12, weight: .bold))
                        Text(card.stamp)
                            .font(.nunito(14, .heavy))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(Color.berry)
                }
                HStack(spacing: 10) {
                    stat(value: "\(card.onRail)", title: "on the rail")
                    stat(value: card.nextPickup?.shortDay ?? "—", title: "next pickup")
                    stat(value: card.lastDrop?.shortDay ?? "—", title: "last drop")
                }
            }
            .padding(16)
        }
        .background(Palette.glass)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color.lilac.opacity(0.35), lineWidth: 1))
        .shadow(color: .black.opacity(0.25), radius: 12, y: 8)
    }

    private func stat(value: String, title: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.fredoka(17, .bold))
                .foregroundStyle(Color.cream)
            Text(title.uppercased())
                .font(.nunito(9, .heavy))
                .tracking(0.6)
                .foregroundStyle(Color.mist)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.plumNight.opacity(0.5)))
    }
}
