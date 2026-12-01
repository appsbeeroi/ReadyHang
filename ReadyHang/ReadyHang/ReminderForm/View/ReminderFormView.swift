import SwiftUI

struct ReminderFormView: View {
    @StateObject private var viewModel: ReminderFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(route: ReminderRoute) {
        _viewModel = StateObject(wrappedValue: ReminderFormViewModel(route: route))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: viewModel.title, art: .elementBauble) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    FieldBox(label: "Remind me to") {
                        CandyTextField(placeholder: "Ask about the lining", text: $viewModel.text, multiline: true, symbol: "bell")
                    }
                    ideas
                    DateField(label: "On", date: $viewModel.day, minDate: Date(), hint: viewModel.hint)
                    Button(action: viewModel.save) {
                        Label("Save reminder", systemImage: "bell.badge")
                    }
                    .buttonStyle(CandyButtonStyle())
                    .disabled(!viewModel.canSave)
                    if viewModel.isEditing {
                        Button(action: viewModel.askDelete) {
                            Label("Remove reminder", systemImage: "trash")
                        }
                        .buttonStyle(GlassButtonStyle(accent: .cherry))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .ticketDialog($viewModel.dialog)
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
        .presentationDetents([.large])
        .sheetChrome()
    }

    private var ideas: some View {
        FlowLayout(spacing: 8) {
            ForEach(viewModel.ideas, id: \.self) { idea in
                ChipButton(title: idea, symbol: "sparkle", isOn: viewModel.text == idea) {
                    viewModel.useIdea(idea)
                }
            }
        }
    }
}
