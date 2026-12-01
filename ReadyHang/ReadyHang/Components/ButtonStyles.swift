import SwiftUI

struct CandyButtonStyle: ButtonStyle {
    var tint: LinearGradient = Palette.candy
    var glow: Color = .berry
    var textColor: Color = .cream
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.fredoka(18, .semibold))
            .foregroundStyle(textColor)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 22)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                Capsule()
                    .fill(tint)
                    .overlay(
                        Capsule()
                            .fill(LinearGradient(colors: [Color.white.opacity(0.35), .clear], startPoint: .top, endPoint: .center))
                            .padding(2)
                    )
            )
            .shadow(color: glow.opacity(configuration.isPressed ? 0.2 : 0.45), radius: configuration.isPressed ? 6 : 16, y: 8)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(isEnabled ? 1 : 0.45)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct GlassButtonStyle: ButtonStyle {
    var accent: Color = .gold

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.fredoka(17, .semibold))
            .foregroundStyle(accent)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(Capsule().fill(Color.plumCard.opacity(0.85)))
            .overlay(Capsule().strokeBorder(accent.opacity(0.55), lineWidth: 1.2))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct PressStyle: ButtonStyle {
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .brightness(configuration.isPressed ? -0.03 : 0)
            .animation(.spring(response: 0.28, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

struct BubbleButton: View {
    let symbol: String
    var tint: Color = .cream
    var fill: Color = .plumCard
    var size: CGFloat = 44
    let action: () -> Void

    var body: some View {
        Button {
            HapticService.tap()
            action()
        } label: {
            Image(systemName: symbol)
                .font(.system(size: size * 0.38, weight: .bold, design: .rounded))
                .foregroundStyle(tint)
                .frame(width: size, height: size)
                .background(Circle().fill(fill.opacity(0.9)))
                .overlay(Circle().strokeBorder(Color.gold.opacity(0.45), lineWidth: 1))
        }
        .buttonStyle(PressStyle(scale: 0.88))
    }
}

struct AddBubble: View {
    let action: () -> Void

    var body: some View {
        Button {
            HapticService.tap()
            action()
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.cream)
                .frame(width: 50, height: 50)
                .background(Circle().fill(Palette.candy))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                .shadow(color: Color.berry.opacity(0.5), radius: 12, y: 6)
        }
        .buttonStyle(PressStyle(scale: 0.86))
    }
}

struct InlineAction: View {
    let title: String
    let symbol: String
    var tint: Color = .gold
    let action: () -> Void

    var body: some View {
        Button {
            HapticService.tap()
            action()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                Text(title)
                    .font(.nunito(14, .heavy))
            }
            .foregroundStyle(tint)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(tint.opacity(0.14)))
        }
        .buttonStyle(PressStyle(scale: 0.92))
    }
}
