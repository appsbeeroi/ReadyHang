import SwiftUI

struct DropFormView: View {
    @StateObject private var viewModel: DropFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(route: DropFormRoute) {
        _viewModel = StateObject(wrappedValue: DropFormViewModel(route: route))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: viewModel.title, art: .elementHanger) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    pieceSection
                    kindSection
                    shopSection
                    dateSection
                    moneySection
                    photoSection
                    remindSection
                    if viewModel.isEditing {
                        deleteButton
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            saveBar
        }
        .ticketDialog($viewModel.dialog)
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
        .presentationDetents([.large])
        .sheetChrome()
    }

    private var pieceSection: some View {
        FieldBox(label: "What did you drop off") {
            VStack(alignment: .leading, spacing: 10) {
                CandyTextField(placeholder: "Wool coat, navy suit…", text: $viewModel.pieceName, symbol: "tshirt")
                if !viewModel.suggestions.isEmpty {
                    ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            ForEach(viewModel.suggestions, id: \.self) { name in
                                ChipButton(title: name, symbol: "arrow.uturn.left", isOn: false) {
                                    viewModel.pickSuggestion(name)
                                }
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
            }
        }
    }

    private var kindSection: some View {
        FieldBox(label: "Type") {
            FlowChips(items: viewModel.kinds) { kind in
                ChipButton(title: kind.name, dot: kind.thread.color, isOn: viewModel.kindID == kind.id) {
                    viewModel.selectKind(kind.id)
                }
            }
        }
    }

    private var shopSection: some View {
        FieldBox(label: "Where", hint: viewModel.promiseHint) {
            VStack(alignment: .leading, spacing: 12) {
                FlowChips(items: viewModel.shops) { shop in
                    ChipButton(title: shop.name, symbol: shop.kind.symbol, isOn: viewModel.shopID == shop.id) {
                        viewModel.selectShop(shop.id)
                    }
                }
                ChipButton(title: "New shop", symbol: "plus", isOn: viewModel.isNewShop) {
                    viewModel.startNewShop()
                }
                if viewModel.isNewShop {
                    VStack(spacing: 10) {
                        CandyTextField(placeholder: "Shop name", text: $viewModel.newShopName, symbol: "storefront")
                        SegmentPicker(items: ShopKind.allCases, selection: $viewModel.newShopKind) { $0.title }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            DateField(label: "Dropped on", date: $viewModel.droppedOn)
            DateField(label: "Ready from", date: $viewModel.readyOn, minDate: viewModel.droppedOn, base: viewModel.droppedOn)
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .foregroundStyle(Color.gold)
                Text(viewModel.summary)
                    .font(.nunito(15, .bold))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.gold.opacity(0.12)))
        }
    }

    private var moneySection: some View {
        VStack(spacing: 16) {
            FieldBox(label: "Price on the ticket") {
                CandyTextField(placeholder: "Optional", text: $viewModel.priceText, keyboard: .decimalPad, symbol: "banknote")
            }
            FieldBox(label: "Note") {
                CandyTextField(placeholder: "Stain on the left sleeve, shorten 2 cm…", text: $viewModel.note, multiline: true, symbol: "pencil.line")
            }
        }
    }

    private var photoSection: some View {
        FieldBox(label: "Ticket photo") {
            ReceiptPhotoControl(image: viewModel.photo, onPick: viewModel.setPhoto, onRemove: viewModel.removePhoto)
        }
    }

    private var remindSection: some View {
        Toggle(isOn: $viewModel.remind) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Remind me")
                    .font(.fredoka(18, .semibold))
                    .foregroundStyle(Color.cream)
                Text(viewModel.remindHint)
                    .font(.nunito(14, .semibold))
                    .foregroundStyle(Color.mist)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .toggleStyle(BaubleToggleStyle())
        .glassCard(radius: 20)
    }

    private var deleteButton: some View {
        Button(action: viewModel.askDelete) {
            Label("Delete ticket", systemImage: "trash")
        }
        .buttonStyle(GlassButtonStyle(accent: .cherry))
    }

    private var saveBar: some View {
        VStack(spacing: 8) {
            if let hint = viewModel.missingHint {
                Text(hint)
                    .font(.nunito(13, .bold))
                    .foregroundStyle(Color.mist)
            }
            Button(action: viewModel.save) {
                Label(viewModel.saveTitle, systemImage: "hanger")
            }
            .buttonStyle(CandyButtonStyle())
            .disabled(!viewModel.canSave)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(
            LinearGradient(colors: [Color.plumNight.opacity(0), Color.plumNight.opacity(0.95)], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        )
    }
}
