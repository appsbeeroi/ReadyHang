import SwiftUI

enum Palette {
    static let candy = LinearGradient(colors: [Color.berry, Color.berryDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let gold = LinearGradient(colors: [Color(red: 1, green: 0.89, blue: 0.6), Color.gold, Color.goldDeep], startPoint: .top, endPoint: .bottom)
    static let grape = LinearGradient(colors: [Color.lilac, Color.grape], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let paper = LinearGradient(colors: [Color(red: 1, green: 0.98, blue: 0.94), Color.cream], startPoint: .top, endPoint: .bottom)
    static let glass = LinearGradient(colors: [Color.plumCard.opacity(0.92), Color.plumDeep.opacity(0.92)], startPoint: .top, endPoint: .bottom)
    static let frost = LinearGradient(colors: [Color.white, Color.frost], startPoint: .topLeading, endPoint: .bottomTrailing)
}

private struct RailTightKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var railTight: Bool {
        get { self[RailTightKey.self] }
        set { self[RailTightKey.self] = newValue }
    }
}

struct RailMeasure: ViewModifier {
    func body(content: Content) -> some View {
        GeometryReader { proxy in
            content
                .environment(\.railTight, proxy.size.height > 0 && proxy.size.height < 740)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}
