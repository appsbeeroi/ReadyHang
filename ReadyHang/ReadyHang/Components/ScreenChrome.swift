import SwiftUI

struct ScreenBackground: View {
    var image: ImageResource = .backgroundMain

    var body: some View {
        Color.plumNight
            .overlay {
                Image(image)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .ignoresSafeArea()
    }
}

struct ScreenHeader<Trailing: View>: View {
    let title: String
    let caption: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(caption.uppercased())
                    .font(.nunito(12, .heavy))
                    .tracking(1.8)
                    .foregroundStyle(Color.gold)
                Text(title)
                    .font(.fredoka(36, .bold))
                    .foregroundStyle(Color.cream)
            }
            Spacer(minLength: 8)
            trailing
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(title: String, caption: String) {
        self.init(title: title, caption: caption) { EmptyView() }
    }
}

struct NavHeader<Trailing: View>: View {
    let title: String
    let back: () -> Void
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            BubbleButton(symbol: "chevron.left", action: back)
            Text(title)
                .font(.fredoka(24, .bold))
                .foregroundStyle(Color.cream)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }
}

extension NavHeader where Trailing == EmptyView {
    init(title: String, back: @escaping () -> Void) {
        self.init(title: title, back: back) { EmptyView() }
    }
}

struct SheetHeader<Trailing: View>: View {
    let title: String
    let art: ImageResource?
    let close: () -> Void
    @ViewBuilder var trailing: Trailing

    var body: some View {
        VStack(spacing: 14) {
            Capsule()
                .fill(Color.mist.opacity(0.35))
                .frame(width: 44, height: 5)
            HStack(spacing: 12) {
                if let art {
                    Image(art)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)
                }
                Text(title)
                    .font(.fredoka(26, .bold))
                    .foregroundStyle(Color.cream)
                    .frame(maxWidth: .infinity, alignment: .leading)
                trailing
                BubbleButton(symbol: "xmark", action: close)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

extension SheetHeader where Trailing == EmptyView {
    init(title: String, art: ImageResource? = nil, close: @escaping () -> Void) {
        self.init(title: title, art: art, close: close) { EmptyView() }
    }
}

struct SectionTitle<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color.gold)
                .frame(width: 6, height: 6)
            Text(title.uppercased())
                .font(.nunito(13, .heavy))
                .tracking(1.6)
                .foregroundStyle(Color.mist)
            Spacer(minLength: 8)
            trailing
        }
    }
}

extension SectionTitle where Trailing == EmptyView {
    init(_ title: String) {
        self.init(title: title) { EmptyView() }
    }
}

struct GlassCard: ViewModifier {
    var radius: CGFloat = 24
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Palette.glass)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [Color.lilac.opacity(0.45), Color.plumLine.opacity(0.25)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    )
            )
    }
}

extension View {
    func glassCard(radius: CGFloat = 24, padding: CGFloat = 16) -> some View {
        modifier(GlassCard(radius: radius, padding: padding))
    }

    func sheetChrome() -> some View {
        self
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(34)
            .presentationBackground {
                ScreenBackground(image: .backgroundSheet)
            }
    }
}
