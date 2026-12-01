import SwiftUI

struct WalkBundleView: View {
    @StateObject private var viewModel: WalkBundleViewModel
    @Environment(\.dismiss) private var dismiss

    init(shopID: UUID) {
        _viewModel = StateObject(wrappedValue: WalkBundleViewModel(shopID: shopID))
    }

    var body: some View {
        VStack(spacing: 0) {
            NavHeader(title: "One walk", back: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    if viewModel.drops.isEmpty {
                        EmptyStateView(art: .elementSeal, title: "All picked up", message: "Nothing is waiting at this shop right now.")
                    } else {
                        list
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            if !viewModel.drops.isEmpty {
                actionBar
            }
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $viewModel.walkSheet) { ref in
            WalkSlipView(walkID: ref.id)
        }
        .sheet(isPresented: $viewModel.dayPick) {
            DatePickSheet(title: "Plan the walk", initial: Date().adding(days: 1), minDate: Date(), quickDays: [0, 1, 2, 3, 7], onPick: viewModel.plan)
        }
    }

    private var hero: some View {
        HStack(spacing: 16) {
            Image(.elementHanger)
                .resizable()
                .scaledToFit()
                .frame(width: 84)
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.shop?.name ?? "Shop")
                    .font(.fredoka(24, .bold))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(viewModel.drops.count.plural("piece")) waiting on their hook")
                    .font(.nunito(15, .bold))
                    .foregroundStyle(Color.mist)
                if let stamp = viewModel.stamp {
                    Text("“\(stamp)”")
                        .font(.nunito(14, .heavy))
                        .foregroundStyle(Color.berry)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .glassCard(radius: 26)
    }

    private var list: some View {
        VStack(spacing: 14) {
            SectionTitle(title: "Tap to pick") {
                Text("\(viewModel.pickedCount) of \(viewModel.drops.count)")
                    .font(.nunito(13, .heavy))
                    .foregroundStyle(Color.gold)
            }
            ForEach(viewModel.cards) { card in
                HStack(alignment: .center, spacing: 12) {
                    checkMark(viewModel.isPicked(card.id))
                    HangerTicketCard(content: card)
                        .opacity(viewModel.isPicked(card.id) ? 1 : 0.55)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.toggle(card.id)
                }
            }
        }
    }

    private func checkMark(_ on: Bool) -> some View {
        ZStack {
            Circle()
                .strokeBorder(on ? Color.pine : Color.plumLine, lineWidth: 2)
                .background(Circle().fill(on ? Color.pine : Color.plumNight.opacity(0.5)))
            if on {
                Image(systemName: "checkmark")
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundStyle(Color.cream)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(width: 30, height: 30)
    }

    private var actionBar: some View {
        VStack(spacing: 10) {
            if let total = viewModel.total {
                Text("To pay at the counter: \(total)")
                    .font(.nunito(14, .heavy))
                    .foregroundStyle(Color.gold)
            }
            HStack(spacing: 10) {
                Button(action: viewModel.walkToday) {
                    Label("Walk now", systemImage: "figure.walk")
                }
                .buttonStyle(GlassButtonStyle())
                Button {
                    viewModel.dayPick = true
                } label: {
                    Label("Plan a day", systemImage: "calendar")
                }
                .buttonStyle(GlassButtonStyle(accent: .frost))
            }
            .disabled(viewModel.pickedCount == 0)
            Button(action: viewModel.collectPicked) {
                Label("Collect \(viewModel.pickedCount.plural("piece"))", systemImage: "checkmark.seal.fill")
            }
            .buttonStyle(CandyButtonStyle(tint: LinearGradient(colors: [Color.pine, Color.pine.opacity(0.78)], startPoint: .top, endPoint: .bottom), glow: .pine))
            .disabled(viewModel.pickedCount == 0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            LinearGradient(colors: [Color.plumNight.opacity(0), Color.plumNight.opacity(0.95)], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        )
    }
}
