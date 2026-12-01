import SwiftUI

struct ShopFormView: View {
    @StateObject private var viewModel: ShopFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(route: ShopFormRoute) {
        _viewModel = StateObject(wrappedValue: ShopFormViewModel(route: route))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: viewModel.title, art: .elementSpool) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    identity
                    contact
                    stampBlock
                    rules
                    Button(action: viewModel.save) {
                        Label("Save shop", systemImage: "storefront")
                    }
                    .buttonStyle(CandyButtonStyle())
                    .disabled(!viewModel.canSave)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
        .presentationDetents([.large])
        .sheetChrome()
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 16) {
            FieldBox(label: "Name") {
                CandyTextField(placeholder: "Shop name", text: $viewModel.name, symbol: "storefront")
            }
            FieldBox(label: "They do") {
                SegmentPicker(items: ShopKind.allCases, selection: $viewModel.kind) { $0.title }
            }
        }
    }

    private var contact: some View {
        VStack(alignment: .leading, spacing: 16) {
            FieldBox(label: "Phone") {
                CandyTextField(placeholder: "Optional", text: $viewModel.phone, keyboard: .phonePad, symbol: "phone")
            }
            FieldBox(label: "Address line") {
                CandyTextField(placeholder: "Corner of Pine and 5th", text: $viewModel.address, symbol: "mappin")
            }
            FieldBox(label: "Note") {
                CandyTextField(placeholder: "Opening hours, parking…", text: $viewModel.note, multiline: true, symbol: "pencil.line")
            }
        }
    }

    private var stampBlock: some View {
        FieldBox(label: "Your stamp", hint: "Shows on every ticket from this shop") {
            VStack(alignment: .leading, spacing: 10) {
                CandyTextField(placeholder: "Careful with silk", text: $viewModel.stamp, symbol: "seal")
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.stampIdeas, id: \.self) { idea in
                        ChipButton(title: idea, isOn: viewModel.stamp == idea) {
                            viewModel.useStamp(idea)
                        }
                    }
                }
            }
        }
    }

    private var rules: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionTitle("House rules")
            FieldBox(label: "They promise it in") {
                CountStepper(value: $viewModel.promisedDays, range: 0...60, unit: "day")
            }
            FieldBox(label: "Free storage after ready") {
                CountStepper(value: $viewModel.holdDays, range: 1...365, unit: "day")
            }
            FieldBox(label: "Storage fee per day") {
                CandyTextField(placeholder: "Optional", text: $viewModel.feeText, keyboard: .decimalPad, symbol: "banknote")
            }
            Text(viewModel.ruleLine)
                .font(.nunito(15, .bold))
                .foregroundStyle(Color.cream)
                .fixedSize(horizontal: false, vertical: true)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.gold.opacity(0.12)))
        }
    }
}
