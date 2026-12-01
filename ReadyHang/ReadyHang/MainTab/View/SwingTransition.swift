import SwiftUI

struct SwingEffect: ViewModifier {
    let amount: CGFloat
    let direction: CGFloat
    let entering: Bool

    func body(content: Content) -> some View {
        let side = entering ? direction : -direction
        content
            .scaleEffect(1 - amount * (entering ? 0.06 : 0.08), anchor: .top)
            .rotationEffect(.degrees(Double(side * amount * (entering ? 5 : 3))), anchor: .top)
            .offset(x: side * amount * (entering ? 80 : 50), y: amount * (entering ? -18 : 24))
            .opacity(1 - Double(amount))
            .blur(radius: amount * (entering ? 2 : 8))
    }
}

extension AnyTransition {
    static func hangerSwing(_ direction: CGFloat) -> AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: SwingEffect(amount: 1, direction: direction, entering: true),
                identity: SwingEffect(amount: 0, direction: direction, entering: true)
            ),
            removal: .modifier(
                active: SwingEffect(amount: 1, direction: direction, entering: false),
                identity: SwingEffect(amount: 0, direction: direction, entering: false)
            )
        )
    }
}
