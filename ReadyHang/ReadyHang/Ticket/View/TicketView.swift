import SwiftUI

struct TicketView: View {
    @StateObject private var viewModel: TicketViewModel
    @Environment(\.dismiss) private var dismiss

    init(dropID: UUID) {
        _viewModel = StateObject(wrappedValue: TicketViewModel(dropID: dropID))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let card = viewModel.card {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HangerTicketCard(content: card)
                        actions
                        timeline
                        details
                        photo
                        moreActions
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
        .onChange(of: viewModel.shouldPop) { _, pop in
            if pop { dismiss() }
        }
        .sheet(item: $viewModel.form) { route in
            DropFormView(route: route)
        }
        .sheet(isPresented: $viewModel.holdPick) {
            DatePickSheet(title: "They hold it until", initial: viewModel.holdInitial, minDate: viewModel.drop?.readyOn, quickDays: [0, 7, 14, 30, 60], onPick: viewModel.setHold)
        }
        .sheet(isPresented: $viewModel.readyPick) {
            DatePickSheet(title: "New ready day", initial: viewModel.drop?.readyOn ?? Date(), minDate: viewModel.drop?.droppedOn, base: viewModel.drop?.droppedOn, onPick: viewModel.setReady)
        }
    }

    private var header: some View {
        NavHeader(title: "Ticket", back: { dismiss() }) {
            BubbleButton(symbol: "pencil", action: viewModel.edit)
        }
    }

    @ViewBuilder
    private var actions: some View {
        if viewModel.isCollected {
            Button(action: viewModel.undoCollect) {
                Label("Back on the rail", systemImage: "arrow.uturn.backward")
            }
            .buttonStyle(GlassButtonStyle())
        } else {
            Button(action: viewModel.collect) {
                Label("Mark as collected", systemImage: "checkmark.seal.fill")
            }
            .buttonStyle(CandyButtonStyle(tint: LinearGradient(colors: [Color.pine, Color.pine.opacity(0.78)], startPoint: .top, endPoint: .bottom), glow: .pine))
        }
    }

    private var timeline: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle("Ticket timeline")
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(viewModel.steps.enumerated()), id: \.element.id) { index, step in
                    stepRow(step, isLast: index == viewModel.steps.count - 1)
                }
            }
            .glassCard()
            if let fee = viewModel.feeLine {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.cherry)
                    Text(fee)
                        .font(.nunito(15, .heavy))
                        .foregroundStyle(Color.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.cherry.opacity(0.18)))
            }
        }
    }

    private func stepRow(_ step: TicketStep, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Circle()
                    .fill(step.isDone ? step.color : Color.plumNight)
                    .frame(width: 16, height: 16)
                    .overlay(Circle().strokeBorder(step.color, lineWidth: 2))
                if !isLast {
                    Rectangle()
                        .fill(Palette.gold)
                        .frame(width: 2)
                        .frame(minHeight: 34)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(step.title)
                    .font(.fredoka(17, .semibold))
                    .foregroundStyle(Color.cream)
                Text(step.date?.longDay ?? "")
                    .font(.nunito(14, .bold))
                    .foregroundStyle(step.color)
                Text(step.detail)
                    .font(.nunito(13, .semibold))
                    .foregroundStyle(Color.mist)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, isLast ? 0 : 14)
            Spacer(minLength: 0)
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle("Details")
            VStack(spacing: 12) {
                detailRow(symbol: "banknote", title: "Price", value: viewModel.priceLine)
                if let shop = viewModel.shop {
                    NavigationLink(value: AppRoute.shop(shop.id)) {
                        detailRow(symbol: shop.kind.symbol, title: shop.kind.title, value: shop.name, chevron: true)
                    }
                    .buttonStyle(PressStyle())
                }
                if !viewModel.note.isEmpty {
                    detailRow(symbol: "pencil.line", title: "Note", value: viewModel.note)
                }
            }
            .glassCard()
        }
    }

    private func detailRow(symbol: String, title: String, value: String, chevron: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Color.gold)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Color.gold.opacity(0.14)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title.uppercased())
                    .font(.nunito(11, .heavy))
                    .tracking(1.2)
                    .foregroundStyle(Color.mist)
                Text(value)
                    .font(.nunito(16, .bold))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundStyle(Color.mist)
                    .padding(.top, 8)
            }
        }
    }

    private var photo: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle("Ticket photo")
            ReceiptPhotoControl(image: viewModel.photo, onPick: viewModel.setPhoto, onRemove: viewModel.removePhoto)
        }
    }

    private var moreActions: some View {
        VStack(spacing: 10) {
            SectionTitle("More")
            if !viewModel.isCollected {
                Button {
                    viewModel.holdPick = true
                } label: {
                    Label("They hold it until…", systemImage: "calendar.badge.clock")
                }
                .buttonStyle(GlassButtonStyle())
                if viewModel.hasCustomHold {
                    Button(action: viewModel.resetHold) {
                        Label("Use the shop rule again", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(GlassButtonStyle(accent: .lilac))
                }
                Button {
                    viewModel.readyPick = true
                } label: {
                    Label("Shop moved the ready day", systemImage: "calendar")
                }
                .buttonStyle(GlassButtonStyle(accent: .frost))
            }
            Button(action: viewModel.sendAgain) {
                Label("Send this piece again", systemImage: "arrow.triangle.2.circlepath")
            }
            .buttonStyle(GlassButtonStyle(accent: .lilac))
            Button(action: viewModel.askDelete) {
                Label("Delete ticket", systemImage: "trash")
            }
            .buttonStyle(GlassButtonStyle(accent: .cherry))
        }
    }
}
