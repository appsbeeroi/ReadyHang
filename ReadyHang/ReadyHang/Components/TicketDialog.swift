import SwiftUI

struct DialogConfig: Identifiable {
    enum Tone {
        case normal
        case danger
        case success
    }

    let id = UUID()
    var art: ImageResource = .elementSnowflake
    var title: String
    var message: String
    var tone: Tone = .normal
    var confirmTitle: String
    var cancelTitle: String? = "Not now"
    var onConfirm: () -> Void = {}
}

struct ToastConfig: Identifiable, Equatable {
    let id = UUID()
    var symbol: String = "checkmark"
    var message: String
    var actionTitle: String?
    var action: (() -> Void)?

    static func == (lhs: ToastConfig, rhs: ToastConfig) -> Bool {
        lhs.id == rhs.id
    }
}

struct TicketDialogCard: View {
    let config: DialogConfig
    let dismiss: () -> Void
    @State private var settled = false

    private var band: LinearGradient {
        switch config.tone {
        case .normal: Palette.grape
        case .danger: LinearGradient(colors: [Color.cherry, Color.berryDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .success: LinearGradient(colors: [Color.pine, Color.frost], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            string
            card
        }
        .rotationEffect(.degrees(settled ? 0 : -6), anchor: .top)
        .onAppear {
            SoundService.shared.play(.dialogBell)
            HapticService.tap()
            withAnimation(.interpolatingSpring(stiffness: 120, damping: 7)) {
                settled = true
            }
        }
    }

    private var string: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Palette.gold)
                .frame(width: 2.5, height: 34)
            Circle()
                .strokeBorder(Palette.gold, lineWidth: 2.5)
                .frame(width: 14, height: 14)
                .offset(y: -2)
        }
    }

    private var card: some View {
        VStack(spacing: 0) {
            ZStack {
                band
                Image(config.art)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 74, height: 74)
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            }
            .frame(height: 112)
            VStack(spacing: 10) {
                Text(config.title)
                    .font(.fredoka(24, .bold))
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.center)
                Text(config.message)
                    .font(.nunito(16, .semibold))
                    .foregroundStyle(Color.ink.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 22)
            .padding(.top, 20)
            .padding(.bottom, 18)
            Perforation(color: .plumLine)
                .padding(.horizontal, 18)
            buttons
                .padding(18)
        }
        .background(Palette.paper)
        .clipShape(TicketShape(radius: 26, notch: 12, sideNotchY: nil))
        .overlay(alignment: .top) {
            Circle()
                .fill(Color.plumDeep)
                .frame(width: 14, height: 14)
                .padding(.top, 10)
        }
        .shadow(color: .black.opacity(0.35), radius: 30, y: 18)
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            Button {
                dismiss()
                config.onConfirm()
            } label: {
                Text(config.confirmTitle)
            }
            .buttonStyle(CandyButtonStyle(
                tint: config.tone == .danger ? LinearGradient(colors: [Color.cherry, Color.berryDeep], startPoint: .top, endPoint: .bottom) : Palette.candy,
                glow: config.tone == .danger ? .cherry : .berry
            ))
            if let cancel = config.cancelTitle {
                Button(action: dismiss) {
                    Text(cancel)
                        .font(.fredoka(17, .semibold))
                        .foregroundStyle(Color.plumCard)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}

struct DialogOverlay: View {
    let config: DialogConfig?
    let dismiss: () -> Void

    var body: some View {
        ZStack {
            if let config {
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                    .onTapGesture {
                        if config.cancelTitle != nil { dismiss() }
                    }
                    .transition(.opacity)
                TicketDialogCard(config: config, dismiss: dismiss)
                    .padding(.horizontal, 30)
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .scale(scale: 0.86).combined(with: .opacity)
                    ))
                    .id(config.id)
            }
        }
    }
}

struct ToastBar: View {
    let toast: ToastConfig
    let close: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: toast.symbol)
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.ink)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Palette.gold))
            Text(toast.message)
                .font(.nunito(15, .bold))
                .foregroundStyle(Color.cream)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            if let title = toast.actionTitle, let action = toast.action {
                Button {
                    action()
                    close()
                } label: {
                    Text(title)
                        .font(.nunito(15, .heavy))
                        .foregroundStyle(Color.berry)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.cream))
                }
                .buttonStyle(PressStyle(scale: 0.9))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Capsule().fill(Color.plumDeep.opacity(0.96)))
        .overlay(Capsule().strokeBorder(Color.gold.opacity(0.5), lineWidth: 1))
        .shadow(color: .black.opacity(0.35), radius: 18, y: 10)
        .padding(.horizontal, 18)
    }
}

extension View {
    func ticketDialog(_ config: Binding<DialogConfig?>) -> some View {
        overlay {
            DialogOverlay(config: config.wrappedValue) {
                withAnimation(.easeInOut(duration: 0.22)) {
                    config.wrappedValue = nil
                }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.72), value: config.wrappedValue?.id)
        }
    }
}
