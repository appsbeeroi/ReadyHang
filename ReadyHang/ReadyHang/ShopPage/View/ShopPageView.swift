import SwiftUI

struct ShopPageView: View {
    @StateObject private var viewModel: ShopPageViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    init(shopID: UUID) {
        _viewModel = StateObject(wrappedValue: ShopPageViewModel(shopID: shopID))
    }

    var body: some View {
        VStack(spacing: 0) {
            NavHeader(title: "Shop", back: { dismiss() }) {
                BubbleButton(symbol: "slider.horizontal.3", action: viewModel.edit)
            }
            if let shop = viewModel.shop {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        hero(shop)
                        promise(shop)
                        hanging
                        history
                        archiveButton(shop)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
            } else {
                Spacer()
            }
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $viewModel.dropForm) { route in
            DropFormView(route: route)
        }
        .sheet(item: $viewModel.shopForm) { route in
            ShopFormView(route: route)
        }
    }

    private func hero(_ shop: Shop) -> some View {
        VStack(spacing: 0) {
            AwningStripes(colors: shop.kind == .tailor ? [.grape, .cream] : [.berry, .cream], count: 13)
                .frame(height: 38)
            VStack(alignment: .leading, spacing: 12) {
                Text(shop.kind.title.uppercased())
                    .font(.nunito(12, .heavy))
                    .tracking(1.6)
                    .foregroundStyle(Color.gold)
                Text(shop.name)
                    .font(.fredoka(30, .bold))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                if !shop.stamp.isEmpty {
                    Text("“\(shop.stamp)”")
                        .font(.nunito(16, .heavy))
                        .foregroundStyle(Color.berry)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !shop.address.isEmpty {
                    Label(shop.address, systemImage: "mappin.and.ellipse")
                        .font(.nunito(15, .bold))
                        .foregroundStyle(Color.mist)
                }
                if !shop.note.isEmpty {
                    Text(shop.note)
                        .font(.nunito(15, .semibold))
                        .foregroundStyle(Color.mist)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 10) {
                    Button(action: viewModel.newDrop) {
                        Label("New drop here", systemImage: "hanger")
                    }
                    .buttonStyle(CandyButtonStyle())
                    if let url = viewModel.phoneURL {
                        Button {
                            openURL(url)
                        } label: {
                            Image(systemName: "phone.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(Color.ink)
                                .frame(width: 54, height: 54)
                                .background(Circle().fill(Palette.gold))
                        }
                        .buttonStyle(PressStyle(scale: 0.88))
                    }
                }
                .padding(.top, 4)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.glass)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(Color.lilac.opacity(0.35), lineWidth: 1))
    }

    private func promise(_ shop: Shop) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle("Promise vs reality")
            VStack(alignment: .leading, spacing: 14) {
                bar(title: "Promised", value: "\(shop.promisedDays.plural("day"))", ratio: viewModel.promisedRatio, color: .gold)
                if let actual = viewModel.actualDays {
                    bar(title: "Your tickets", value: String(format: "%.1f days", actual), ratio: viewModel.promiseRatio, color: viewModel.promiseRatio > viewModel.promisedRatio ? .cherry : .pine)
                }
                Text(viewModel.promiseLine)
                    .font(.nunito(15, .semibold))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                Divider().overlay(Color.plumLine)
                HStack(spacing: 10) {
                    Image(systemName: "clock.badge.exclamationmark")
                        .foregroundStyle(Color.cherry)
                    Text(viewModel.feeLine)
                        .font(.nunito(15, .bold))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let spent = viewModel.totalSpent {
                    HStack(spacing: 10) {
                        Image(systemName: "banknote")
                            .foregroundStyle(Color.gold)
                        Text("Spent here: \(spent)")
                            .font(.nunito(15, .bold))
                            .foregroundStyle(Color.cream)
                    }
                }
            }
            .glassCard()
        }
    }

    private func bar(title: String, value: String, ratio: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.nunito(13, .heavy))
                    .foregroundStyle(Color.mist)
                Spacer()
                Text(value)
                    .font(.fredoka(16, .semibold))
                    .foregroundStyle(Color.cream)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.plumNight.opacity(0.6))
                    Capsule().fill(color).frame(width: max(10, proxy.size.width * ratio))
                }
            }
            .frame(height: 10)
        }
    }

    @ViewBuilder
    private var hanging: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("Hanging there now")
            if viewModel.hanging.isEmpty {
                Text("Nothing at this shop right now.")
                    .font(.nunito(15, .semibold))
                    .foregroundStyle(Color.mist)
                    .glassCard()
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(viewModel.hanging) { card in
                    VStack(spacing: 8) {
                        NavigationLink(value: AppRoute.ticket(card.id)) {
                            HangerTicketCard(content: card)
                        }
                        .buttonStyle(PressStyle())
                        HStack {
                            Spacer()
                            InlineAction(title: "Collected", symbol: "checkmark.seal", tint: .pine) {
                                viewModel.collect(card.id)
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var history: some View {
        if !viewModel.history.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle("Past pickups")
                VStack(spacing: 10) {
                    ForEach(viewModel.history) { drop in
                        NavigationLink(value: AppRoute.ticket(drop.id)) {
                            HStack(spacing: 12) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(Color.pine)
                                Text(viewModel.pieceName(drop))
                                    .font(.nunito(16, .bold))
                                    .foregroundStyle(Color.cream)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 6)
                                Text(drop.collectedOn?.shortDay ?? "")
                                    .font(.nunito(13, .heavy))
                                    .foregroundStyle(Color.mist)
                                if let price = drop.price {
                                    Text(price.money)
                                        .font(.nunito(13, .heavy))
                                        .foregroundStyle(Color.gold)
                                }
                            }
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .glassCard()
            }
        }
    }

    private func archiveButton(_ shop: Shop) -> some View {
        Button(action: viewModel.toggleArchive) {
            Label(shop.isArchived ? "Bring back to the list" : "Archive this shop", systemImage: shop.isArchived ? "tray.and.arrow.up" : "archivebox")
        }
        .buttonStyle(GlassButtonStyle(accent: shop.isArchived ? .pine : .cherry))
    }
}
