import SwiftUI

struct RailView: View {
    @StateObject private var viewModel = RailViewModel()

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            VStack(spacing: 0) {
                header
                shopRail
                ScrollView {
                    LazyVStack(spacing: 16) {
                        if viewModel.isEmpty {
                            emptyState
                        } else {
                            controls
                            bundles
                            cards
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
        .sheet(item: $viewModel.holdPick) { ref in
            DatePickSheet(title: "They hold it until", initial: viewModel.holdInitial(ref.id), minDate: viewModel.holdMinimum(ref.id), quickDays: [0, 7, 14, 30, 60]) { date in
                viewModel.setHold(ref.id, date)
            }
        }
    }

    private var header: some View {
        ScreenHeader(title: "Rail", caption: viewModel.caption) {
            AddBubble(action: viewModel.newDrop)
        }
    }

    private var shopRail: some View {
        ZStack(alignment: .top) {
            Image(.elementGarland)
                .resizable()
                .scaledToFit()
                .frame(height: 34)
                .frame(maxWidth: .infinity)
                .opacity(0.9)
                .allowsHitTesting(false)
            if !viewModel.bulbs.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ChipButton(title: "All shops", symbol: "sparkles", isOn: viewModel.shopFilter == nil) {
                            viewModel.toggleShop(nil)
                        }
                        ForEach(viewModel.bulbs) { bulb in
                            ChipButton(title: bulb.name, dot: .gold, count: bulb.count, isOn: viewModel.shopFilter == bulb.id) {
                                viewModel.toggleShop(bulb.id)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .scrollIndicators(.hidden)
                .padding(.top, 34)
            }
        }
        .padding(.bottom, 8)
    }

    private var controls: some View {
        VStack(spacing: 12) {
            SearchField(text: $viewModel.search, placeholder: "Find a piece or a shop")
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(RailFilter.allCases) { item in
                        ChipButton(title: item.title, dot: item.status?.color, count: viewModel.count(item), isOn: viewModel.filter == item) {
                            viewModel.setFilter(item)
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
            HStack(spacing: 8) {
                Text(viewModel.resultsCaption.uppercased())
                    .font(.nunito(12, .heavy))
                    .tracking(1.2)
                    .foregroundStyle(Color.mist)
                Spacer()
                ForEach(RailSort.allCases) { item in
                    Button {
                        viewModel.setSort(item)
                    } label: {
                        Text(item.title)
                            .font(.nunito(13, .heavy))
                            .foregroundStyle(viewModel.sort == item ? Color.gold : Color.mist.opacity(0.7))
                            .underline(viewModel.sort == item, color: Color.gold)
                    }
                    .buttonStyle(PressStyle(scale: 0.92))
                }
            }
        }
    }

    @ViewBuilder
    private var bundles: some View {
        ForEach(viewModel.bundles) { bundle in
            bundleCard(bundle)
        }
    }

    private func bundleCard(_ bundle: RailBundle) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(.elementHanger)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 62)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ONE WALK")
                        .font(.nunito(11, .heavy))
                        .tracking(1.6)
                        .foregroundStyle(Color.gold)
                    Text(bundle.shopName)
                        .font(.fredoka(20, .bold))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(bundle.dropIDs.count) pieces ready: \(bundle.pieces)")
                        .font(.nunito(14, .semibold))
                        .foregroundStyle(Color.mist)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Button {
                    viewModel.openBundle(bundle.id)
                } label: {
                    Label("Open walk", systemImage: "figure.walk")
                }
                .buttonStyle(GlassButtonStyle())
                Button {
                    viewModel.collectBundle(bundle)
                } label: {
                    Label("Collect all", systemImage: "checkmark.seal")
                }
                .buttonStyle(CandyButtonStyle(tint: LinearGradient(colors: [Color.pine, Color.pine.opacity(0.75)], startPoint: .top, endPoint: .bottom), glow: .pine))
            }
        }
        .glassCard(radius: 26)
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Palette.gold, lineWidth: 1.2)
        )
    }

    @ViewBuilder
    private var cards: some View {
        if viewModel.cards.isEmpty {
            EmptyStateView(art: .elementSnowflake, title: "No tickets here", message: "Try another filter or clear the search.")
        } else {
            ForEach(viewModel.cards) { card in
                HangerTicketCard(content: card) {
                    viewModel.collect(card.id)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.open(card.id)
                }
                .contextMenu {
                    Button {
                        viewModel.open(card.id)
                    } label: {
                        Label("Open ticket", systemImage: "doc.text")
                    }
                    Button {
                        viewModel.askHold(card.id)
                    } label: {
                        Label("They hold it until…", systemImage: "calendar.badge.clock")
                    }
                    Button {
                        viewModel.form = .edit(card.id)
                    } label: {
                        Label("Edit drop", systemImage: "pencil")
                    }
                }
                .transition(.asymmetric(insertion: .opacity.combined(with: .move(edge: .top)), removal: .scale(scale: 0.8).combined(with: .opacity)))
            }
        }
    }

    private var emptyState: some View {
        EmptyStateView(
            art: .elementEmptyRail,
            title: "Your rail is empty",
            message: "Dropped a coat at the cleaner or a suit at the tailor? Hang the ticket here and never miss the pickup day.",
            actionTitle: "Hang a ticket",
            action: viewModel.newDrop
        )
        .padding(.top, 30)
    }
}
