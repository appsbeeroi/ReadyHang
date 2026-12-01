import SwiftUI

struct TicketShape: Shape {
    var radius: CGFloat = 20
    var notch: CGFloat = 10
    var stubFromTrailing: CGFloat?
    var sideNotchY: CGFloat?

    func path(in rect: CGRect) -> Path {
        var base = Path(roundedRect: rect, cornerRadius: radius, style: .continuous)
        if let stub = stubFromTrailing {
            let x = rect.maxX - stub
            base = base.subtracting(Path(ellipseIn: CGRect(x: x - notch, y: rect.minY - notch, width: notch * 2, height: notch * 2)))
            base = base.subtracting(Path(ellipseIn: CGRect(x: x - notch, y: rect.maxY - notch, width: notch * 2, height: notch * 2)))
        }
        if let ratio = sideNotchY {
            let y = rect.minY + rect.height * ratio
            base = base.subtracting(Path(ellipseIn: CGRect(x: rect.minX - notch, y: y - notch, width: notch * 2, height: notch * 2)))
            base = base.subtracting(Path(ellipseIn: CGRect(x: rect.maxX - notch, y: y - notch, width: notch * 2, height: notch * 2)))
        }
        return base
    }
}

struct TagShape: Shape {
    var radius: CGFloat = 18
    var cut: CGFloat = 26
    var hole: CGFloat = 14
    var holeTop: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r = radius
        path.move(to: CGPoint(x: rect.minX + cut, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cut))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), control: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cut))
        path.closeSubpath()
        let punch = Path(ellipseIn: CGRect(x: rect.midX - hole / 2, y: rect.minY + holeTop, width: hole, height: hole))
        return path.subtracting(punch)
    }
}

struct Perforation: View {
    var axis: Axis = .horizontal
    var color: Color = .mist

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                if axis == .horizontal {
                    path.move(to: CGPoint(x: 0, y: proxy.size.height / 2))
                    path.addLine(to: CGPoint(x: proxy.size.width, y: proxy.size.height / 2))
                } else {
                    path.move(to: CGPoint(x: proxy.size.width / 2, y: 0))
                    path.addLine(to: CGPoint(x: proxy.size.width / 2, y: proxy.size.height))
                }
            }
            .stroke(color.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [2, 6]))
        }
        .frame(width: axis == .vertical ? 2 : nil, height: axis == .horizontal ? 2 : nil)
    }
}

struct AwningStripes: View {
    var colors: [Color] = [.berry, .cream]
    var count = 9

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width / CGFloat(count)
            ZStack(alignment: .top) {
                HStack(spacing: 0) {
                    ForEach(0..<count, id: \.self) { index in
                        Rectangle()
                            .fill(colors[index % colors.count])
                            .frame(width: width)
                    }
                }
                .frame(height: proxy.size.height - width / 2)
                HStack(spacing: 0) {
                    ForEach(0..<count, id: \.self) { index in
                        Circle()
                            .fill(colors[index % colors.count])
                            .frame(width: width, height: width)
                    }
                }
                .offset(y: proxy.size.height - width)
            }
        }
    }
}
