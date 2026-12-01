import SwiftUI

struct GarlandLoader: View {
    let count: Int
    let lit: Int

    private let colors: [Color] = [.berry, .gold, .frost, .lilac]

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let sag: CGFloat = 22
            ZStack {
                wire(width: width, sag: sag)
                ForEach(0..<count, id: \.self) { index in
                    let t = CGFloat(index + 1) / CGFloat(count + 1)
                    let x = width * t
                    let y = 6 + 4 * sag * t * (1 - t)
                    bulb(index: index)
                        .rotationEffect(.degrees(Double((t - 0.5) * -40)), anchor: .top)
                        .position(x: x, y: y + 14)
                }
            }
        }
    }

    private func wire(width: CGFloat, sag: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 6))
            path.addQuadCurve(to: CGPoint(x: width, y: 6), control: CGPoint(x: width / 2, y: 6 + sag * 2))
        }
        .stroke(Palette.gold, style: StrokeStyle(lineWidth: 2, lineCap: .round))
    }

    private func bulb(index: Int) -> some View {
        let on = index < lit
        let color = colors[index % colors.count]
        return VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Palette.gold)
                .frame(width: 9, height: 7)
            Capsule()
                .fill(on ? color : Color.plumLine.opacity(0.7))
                .frame(width: 15, height: 22)
                .overlay(alignment: .topLeading) {
                    Capsule()
                        .fill(Color.white.opacity(on ? 0.6 : 0.15))
                        .frame(width: 3.5, height: 8)
                        .offset(x: 3, y: 4)
                }
                .background {
                    if on {
                        Circle()
                            .fill(color.opacity(0.55))
                            .frame(width: 46, height: 46)
                            .blur(radius: 12)
                    }
                }
        }
        .scaleEffect(on ? 1 : 0.88)
    }
}
