import SwiftUI

struct HangerTabBar: View {
    let selected: AppTab
    let swing: Double
    let onSelect: (AppTab) -> Void
    @Namespace private var space

    var body: some View {
        ZStack(alignment: .top) {
            plate
            rail
            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in
                    item(tab)
                }
            }
            .padding(.horizontal, 8)
        }
        .frame(height: 76)
        .padding(.horizontal, 14)
    }

    private var plate: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(.ultraThinMaterial)
            .environment(\.colorScheme, .dark)
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(LinearGradient(colors: [Color.plumCard.opacity(0.85), Color.plumNight.opacity(0.92)], startPoint: .top, endPoint: .bottom))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(LinearGradient(colors: [Color.gold.opacity(0.6), Color.plumLine.opacity(0.3)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.4), radius: 24, y: 12)
    }

    private var rail: some View {
        Capsule()
            .fill(Palette.gold)
            .frame(height: 3)
            .padding(.horizontal, 26)
            .padding(.top, 9)
    }

    private func item(_ tab: AppTab) -> some View {
        let isOn = tab == selected
        return Button {
            onSelect(tab)
        } label: {
            ZStack(alignment: .top) {
                if isOn {
                    tag(tab)
                        .matchedGeometryEffect(id: "tag", in: space)
                        .rotationEffect(.degrees(swing), anchor: .top)
                } else {
                    VStack(spacing: 4) {
                        Image(tab.icon)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 24, height: 24)
                        Text(tab.title)
                            .font(.nunito(10, .heavy))
                    }
                    .foregroundStyle(Color.mist.opacity(0.85))
                    .padding(.top, 22)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 76, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle(scale: 0.9))
        .accessibilityLabel(tab.title)
    }

    private func tag(_ tab: AppTab) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Palette.gold)
                .frame(width: 2, height: 10)
                .padding(.top, 11)
            VStack(spacing: 2) {
                Image(tab.selectedIcon)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color.berry)
                Text(tab.title)
                    .font(.nunito(10, .heavy))
                    .foregroundStyle(Color.ink)
            }
            .padding(.top, 15)
            .padding(.bottom, 5)
            .frame(width: 62)
            .background(
                TagShape(radius: 12, cut: 14, hole: 7, holeTop: 4)
                    .fill(Palette.paper)
                    .shadow(color: Color.berry.opacity(0.45), radius: 10, y: 4)
            )
            .offset(y: -6)
        }
    }
}
