import SwiftUI

struct WalkSlipView: View {
    @StateObject private var viewModel: WalkSlipViewModel
    @Environment(\.dismiss) private var dismiss

    init(walkID: UUID) {
        _viewModel = StateObject(wrappedValue: WalkSlipViewModel(walkID: walkID))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: viewModel.title, art: .elementGarland) { dismiss() }
            progress
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ForEach(Array(viewModel.stops.enumerated()), id: \.element.id) { index, stop in
                        stopCard(stop, number: index + 1)
                    }
                    if !viewModel.isClosed {
                        Button(action: viewModel.askDelete) {
                            Label("Cancel this walk", systemImage: "xmark.circle")
                        }
                        .buttonStyle(GlassButtonStyle(accent: .cherry))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
            if !viewModel.isClosed {
                closeBar
            }
        }
        .ticketDialog($viewModel.dialog)
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
        .presentationDetents([.large])
        .sheetChrome()
    }

    private var progress: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(viewModel.amountLine)
                    .font(.nunito(14, .heavy))
                    .foregroundStyle(Color.gold)
                Spacer()
                Text("\(viewModel.checkedCount)/\(viewModel.totalCount)")
                    .font(.fredoka(18, .bold))
                    .foregroundStyle(Color.cream)
                    .contentTransition(.numericText())
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.plumNight.opacity(0.6))
                    Capsule()
                        .fill(LinearGradient(colors: [Color.frost, Color.pine], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(10, proxy.size.width * viewModel.progress))
                }
            }
            .frame(height: 8)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.progress)
    }

    private func stopCard(_ stop: WalkStop, number: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text("\(number)")
                    .font(.fredoka(18, .bold))
                    .foregroundStyle(Color.ink)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Palette.gold))
                VStack(alignment: .leading, spacing: 2) {
                    Text(stop.name)
                        .font(.fredoka(20, .bold))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                    if !stop.stamp.isEmpty {
                        Text("“\(stop.stamp)”")
                            .font(.nunito(13, .heavy))
                            .foregroundStyle(Color.berry)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 6)
                if !viewModel.isClosed {
                    BubbleButton(symbol: "arrow.up", size: 34) { viewModel.move(stop.id, by: -1) }
                        .opacity(viewModel.canMove(stop.id, by: -1) ? 1 : 0.3)
                        .disabled(!viewModel.canMove(stop.id, by: -1))
                    BubbleButton(symbol: "arrow.down", size: 34) { viewModel.move(stop.id, by: 1) }
                        .opacity(viewModel.canMove(stop.id, by: 1) ? 1 : 0.3)
                        .disabled(!viewModel.canMove(stop.id, by: 1))
                }
            }
            ForEach(stop.items) { item in
                itemRow(item)
            }
        }
        .glassCard(radius: 26)
    }

    private func itemRow(_ item: WalkItem) -> some View {
        let checked = viewModel.isChecked(item.id)
        return Button {
            viewModel.toggle(item.id)
        } label: {
            HStack(spacing: 12) {
                thumb(item)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.piece)
                        .font(.fredoka(18, .semibold))
                        .foregroundStyle(Color.ink)
                        .strikethrough(checked, color: Color.ink.opacity(0.5))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        if let price = item.price {
                            Text(price.money)
                                .font(.nunito(13, .heavy))
                                .foregroundStyle(Color.ink.opacity(0.6))
                        }
                        if let fee = item.fee {
                            Text("+\(fee.money) storage")
                                .font(.nunito(13, .heavy))
                                .foregroundStyle(Color.cherry)
                        }
                    }
                }
                Spacer(minLength: 6)
                ZStack {
                    Circle()
                        .strokeBorder(checked ? Color.pine : Color.plumLine.opacity(0.6), style: StrokeStyle(lineWidth: 2, dash: checked ? [] : [3, 3]))
                    if checked {
                        Image(.elementSeal)
                            .resizable()
                            .transition(.scale(scale: 1.8).combined(with: .opacity))
                    }
                }
                .frame(width: 42, height: 42)
                .rotationEffect(.degrees(checked ? -12 : 0))
            }
            .padding(12)
            .background(Palette.paper)
            .clipShape(TicketShape(radius: 18, notch: 8, sideNotchY: 0.5))
        }
        .buttonStyle(PressStyle())
    }

    @ViewBuilder
    private func thumb(_ item: WalkItem) -> some View {
        if let image = viewModel.photo(item.photoName) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 46, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        } else {
            Image(.elementTicket)
                .resizable()
                .scaledToFit()
                .frame(width: 46, height: 56)
                .overlay(alignment: .bottom) {
                    Capsule()
                        .fill(item.thread.color)
                        .frame(width: 30, height: 4)
                }
        }
    }

    private var closeBar: some View {
        Button(action: viewModel.askClose) {
            Label(viewModel.checkedCount == viewModel.totalCount ? "Close the walk" : "Close with \(viewModel.checkedCount) ticked", systemImage: "flag.checkered")
        }
        .buttonStyle(CandyButtonStyle(tint: LinearGradient(colors: [Color.pine, Color.pine.opacity(0.78)], startPoint: .top, endPoint: .bottom), glow: .pine))
        .disabled(viewModel.checkedCount == 0)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            LinearGradient(colors: [Color.plumNight.opacity(0), Color.plumNight.opacity(0.95)], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        )
    }
}
