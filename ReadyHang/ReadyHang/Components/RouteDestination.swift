import SwiftUI

struct RouteDestination: View {
    let route: AppRoute

    var body: some View {
        switch route {
        case .ticket(let id):
            TicketView(dropID: id)
        case .bundle(let id):
            WalkBundleView(shopID: id)
        case .shop(let id):
            ShopPageView(shopID: id)
        case .piece(let id):
            PieceView(pieceID: id)
        case .privacy:
            PrivacyPolicyView()
        }
    }
}
