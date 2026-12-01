import SwiftUI

struct TonePickerView: View {
    @StateObject private var viewModel: TonePickerViewModel
    @Environment(\.dismiss) private var dismiss

    init(event: SoundEvent) {
        _viewModel = StateObject(wrappedValue: TonePickerViewModel(event: event))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: viewModel.title, art: .elementBauble) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(viewModel.event.detail)
                        .font(.nunito(15, .semibold))
                        .foregroundStyle(Color.mist)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 6)
                    ForEach(viewModel.tones) { tone in
                        toneRow(tone)
                    }
                    InlineAction(title: "Back to \(viewModel.event.defaultTone.title)", symbol: "arrow.counterclockwise", action: viewModel.reset)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .presentationDetents([.large])
        .sheetChrome()
    }

    private func toneRow(_ tone: SoundTone) -> some View {
        let isOn = viewModel.selected == tone
        return Button {
            viewModel.choose(tone)
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(isOn ? AnyShapeStyle(Palette.candy) : AnyShapeStyle(Color.plumNight.opacity(0.6)))
                        .frame(width: 46, height: 46)
                    Image(systemName: viewModel.playing == tone ? "waveform" : "bell.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(isOn ? Color.cream : Color.gold)
                        .symbolEffect(.variableColor.iterative, isActive: viewModel.playing == tone)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(tone.title)
                        .font(.fredoka(18, .semibold))
                        .foregroundStyle(Color.cream)
                    Text(tone.mood)
                        .font(.nunito(13, .bold))
                        .foregroundStyle(Color.mist)
                }
                Spacer(minLength: 4)
                if isOn {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.gold)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .glassCard(radius: 20, padding: 12)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(isOn ? Color.gold : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(PressStyle())
    }
}
