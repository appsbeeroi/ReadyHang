import SwiftUI

struct KindFormView: View {
    @StateObject private var viewModel: KindFormViewModel
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    init(route: KindFormRoute) {
        _viewModel = StateObject(wrappedValue: KindFormViewModel(route: route))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: viewModel.title, art: .elementSpool) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    preview
                    FieldBox(label: "Name", hint: viewModel.usageLine) {
                        CandyTextField(placeholder: "Curtains, wedding dress…", text: $viewModel.name, symbol: "tshirt")
                    }
                    threads
                    Toggle(isOn: $viewModel.isHidden) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Hide from new drops")
                                .font(.fredoka(17, .semibold))
                                .foregroundStyle(Color.cream)
                            Text("Old pieces keep their type")
                                .font(.nunito(13, .semibold))
                                .foregroundStyle(Color.mist)
                        }
                    }
                    .toggleStyle(BaubleToggleStyle())
                    .glassCard(radius: 20)
                    Button(action: viewModel.save) {
                        Label("Save type", systemImage: "checkmark")
                    }
                    .buttonStyle(CandyButtonStyle())
                    .disabled(!viewModel.canSave)
                    if viewModel.isEditing {
                        Button(action: viewModel.askDelete) {
                            Label("Delete type", systemImage: "trash")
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

    private var preview: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(viewModel.thread.color.opacity(0.25))
                    .frame(width: 74, height: 74)
                Image(.tabAtelierSelected)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(viewModel.thread.color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(viewModel.name.trimmed.isEmpty ? "New type" : viewModel.name)
                    .font(.fredoka(22, .bold))
                    .foregroundStyle(Color.cream)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(viewModel.thread.title) thread")
                    .font(.nunito(14, .heavy))
                    .foregroundStyle(viewModel.thread.color)
            }
            Spacer(minLength: 0)
        }
        .glassCard(radius: 24)
    }

    private var threads: some View {
        FieldBox(label: "Thread colour") {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(ThreadColor.allCases) { color in
                    Button {
                        viewModel.pick(color)
                    } label: {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(color.color)
                                .frame(width: 44, height: 44)
                                .overlay(Circle().strokeBorder(Color.white.opacity(viewModel.thread == color ? 0.95 : 0.25), lineWidth: viewModel.thread == color ? 3 : 1))
                                .scaleEffect(viewModel.thread == color ? 1.1 : 1)
                            Text(color.title)
                                .font(.nunito(12, .heavy))
                                .foregroundStyle(viewModel.thread == color ? Color.cream : Color.mist)
                        }
                    }
                    .buttonStyle(PressStyle(scale: 0.88))
                }
            }
            .glassCard(radius: 22, padding: 14)
        }
    }
}
