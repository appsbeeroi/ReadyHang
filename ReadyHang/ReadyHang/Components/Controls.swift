import SwiftUI

struct ChipButton: View {
    let title: String
    var symbol: String?
    var dot: Color?
    var count: Int?
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button {
            HapticService.select()
            action()
        } label: {
            HStack(spacing: 6) {
                if let dot {
                    Circle()
                        .fill(dot)
                        .frame(width: 9, height: 9)
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.4), lineWidth: 1))
                }
                if let symbol {
                    Image(systemName: symbol)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                Text(title)
                    .font(.nunito(14, .heavy))
                if let count {
                    Text("\(count)")
                        .font(.nunito(12, .heavy))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(Capsule().fill(isOn ? Color.ink.opacity(0.15) : Color.cream.opacity(0.12)))
                }
            }
            .foregroundStyle(isOn ? Color.ink : Color.mist)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                Capsule().fill(isOn ? AnyShapeStyle(Palette.gold) : AnyShapeStyle(Color.plumCard.opacity(0.8)))
            )
            .overlay(Capsule().strokeBorder(isOn ? Color.clear : Color.plumLine, lineWidth: 1))
        }
        .buttonStyle(PressStyle(scale: 0.93))
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isOn)
    }
}

struct FieldBox<Content: View>: View {
    let label: String
    var hint: String?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label.uppercased())
                .font(.nunito(12, .heavy))
                .tracking(1.4)
                .foregroundStyle(Color.mist)
            content
            if let hint {
                Text(hint)
                    .font(.nunito(13, .semibold))
                    .foregroundStyle(Color.lilac)
            }
        }
    }
}

struct CandyTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var multiline = false
    var symbol: String?
    @FocusState private var focused: Bool

    private var wraps: Bool {
        multiline || keyboard == .default
    }

    var body: some View {
        HStack(alignment: multiline ? .top : .center, spacing: 10) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(focused ? Color.berry : Color.mist)
                    .padding(.top, multiline ? 2 : 0)
            }
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Color.mist.opacity(0.55)), axis: wraps ? .vertical : .horizontal)
                .font(.nunito(17, .semibold))
                .foregroundStyle(Color.cream)
                .tint(Color.berry)
                .keyboardType(keyboard)
                .focused($focused)
                .frame(minHeight: multiline ? 66 : nil, alignment: .topLeading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.plumNight.opacity(0.55)))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(focused ? Color.berry : Color.plumLine, lineWidth: focused ? 1.6 : 1)
        )
        .animation(.easeOut(duration: 0.2), value: focused)
    }
}

struct BaubleToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            HapticService.select()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.62)) {
                configuration.isOn.toggle()
            }
        } label: {
            HStack(spacing: 12) {
                configuration.label
                Spacer(minLength: 8)
                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    Capsule()
                        .fill(configuration.isOn ? AnyShapeStyle(Palette.candy) : AnyShapeStyle(Color.plumNight.opacity(0.7)))
                        .frame(width: 58, height: 34)
                        .overlay(Capsule().strokeBorder(configuration.isOn ? Color.white.opacity(0.3) : Color.plumLine, lineWidth: 1))
                    ZStack {
                        Circle()
                            .fill(configuration.isOn ? Palette.gold : LinearGradient(colors: [Color.mist, Color.lilac], startPoint: .top, endPoint: .bottom))
                        Circle()
                            .fill(Color.white.opacity(0.55))
                            .frame(width: 7, height: 7)
                            .offset(x: -5, y: -5)
                        Capsule()
                            .fill(Color.goldDeep)
                            .frame(width: 8, height: 4)
                            .offset(y: -14)
                    }
                    .frame(width: 26, height: 26)
                    .padding(.horizontal, 4)
                    .shadow(color: Color.black.opacity(0.25), radius: 3, y: 2)
                }
            }
        }
        .buttonStyle(PressStyle(scale: 0.98))
    }
}

struct CountStepper: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    let unit: String

    var body: some View {
        HStack(spacing: 0) {
            stepButton(symbol: "minus", delta: -1)
            VStack(spacing: 0) {
                Text("\(value)")
                    .font(.fredoka(26, .bold))
                    .foregroundStyle(Color.cream)
                    .contentTransition(.numericText(value: Double(value)))
                Text(value == 1 ? unit : unit + "s")
                    .font(.nunito(12, .heavy))
                    .foregroundStyle(Color.mist)
            }
            .frame(maxWidth: .infinity)
            stepButton(symbol: "plus", delta: 1)
        }
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.plumNight.opacity(0.55)))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.plumLine, lineWidth: 1))
    }

    private func stepButton(symbol: String, delta: Int) -> some View {
        Button {
            let next = value + delta
            guard range.contains(next) else { return }
            HapticService.select()
            withAnimation(.snappy) {
                value = next
            }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Palette.gold))
        }
        .buttonStyle(PressStyle(scale: 0.86))
        .opacity(range.contains(value + delta) ? 1 : 0.35)
    }
}

struct StatusPill: View {
    let status: DropStatus
    var compact = false

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(status.color)
                .frame(width: 7, height: 7)
            Text(status.title)
                .font(.nunito(compact ? 12 : 13, .heavy))
        }
        .foregroundStyle(status == .ready ? Color.goldDeep : status.color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(status.color.opacity(0.18)))
    }
}

struct SegmentPicker<Item: Hashable>: View {
    let items: [Item]
    @Binding var selection: Item
    let title: (Item) -> String
    @Namespace private var space

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items, id: \.self) { item in
                Button {
                    HapticService.select()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selection = item
                    }
                } label: {
                    Text(title(item))
                        .font(.nunito(14, .heavy))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(selection == item ? Color.ink : Color.mist)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 4)
                        .background {
                            if selection == item {
                                Capsule()
                                    .fill(Palette.gold)
                                    .matchedGeometryEffect(id: "segment", in: space)
                            }
                        }
                }
                .buttonStyle(PressStyle(scale: 0.95))
            }
        }
        .padding(4)
        .background(Capsule().fill(Color.plumNight.opacity(0.6)))
        .overlay(Capsule().strokeBorder(Color.plumLine, lineWidth: 1))
    }
}

struct EmptyStateView: View {
    let art: ImageResource
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?
    @State private var swing = false

    var body: some View {
        VStack(spacing: 14) {
            Image(art)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 240, maxHeight: 150)
                .rotationEffect(.degrees(swing ? 2.5 : -2.5), anchor: .top)
                .animation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true), value: swing)
            Text(title)
                .font(.fredoka(24, .bold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.nunito(16, .semibold))
                .foregroundStyle(Color.mist)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let actionTitle, let action {
                Button(action: action) {
                    Label(actionTitle, systemImage: "plus")
                }
                .buttonStyle(CandyButtonStyle())
                .padding(.top, 6)
                .padding(.horizontal, 30)
            }
        }
        .padding(.vertical, 30)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .onAppear { swing = true }
    }
}

struct SearchField: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Color.mist)
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Color.mist.opacity(0.6)))
                .font(.nunito(16, .semibold))
                .foregroundStyle(Color.cream)
                .tint(Color.berry)
                .submitLabel(.search)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 17))
                        .foregroundStyle(Color.mist)
                }
                .buttonStyle(PressStyle(scale: 0.85))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Capsule().fill(Color.plumNight.opacity(0.55)))
        .overlay(Capsule().strokeBorder(Color.plumLine, lineWidth: 1))
    }
}
