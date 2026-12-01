import SwiftUI

enum Fredoka: String {
    case medium = "Fredoka-Medium"
    case semibold = "Fredoka-SemiBold"
    case bold = "Fredoka-Bold"
}

enum Nunito: String {
    case regular = "Nunito-Regular"
    case semibold = "Nunito-SemiBold"
    case bold = "Nunito-Bold"
    case heavy = "Nunito-ExtraBold"
}

extension Font {
    static func fredoka(_ size: CGFloat, _ weight: Fredoka = .semibold) -> Font {
        .custom(weight.rawValue, size: size)
    }

    static func nunito(_ size: CGFloat, _ weight: Nunito = .regular) -> Font {
        .custom(weight.rawValue, size: size)
    }
}
