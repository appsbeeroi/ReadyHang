import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case rail
    case days
    case shops
    case kept
    case atelier

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .rail: "Rail"
        case .days: "Days"
        case .shops: "Shops"
        case .kept: "Kept"
        case .atelier: "Atelier"
        }
    }

    var icon: ImageResource {
        switch self {
        case .rail: .tabRail
        case .days: .tabDays
        case .shops: .tabShops
        case .kept: .tabKept
        case .atelier: .tabAtelier
        }
    }

    var selectedIcon: ImageResource {
        switch self {
        case .rail: .tabRailSelected
        case .days: .tabDaysSelected
        case .shops: .tabShopsSelected
        case .kept: .tabKeptSelected
        case .atelier: .tabAtelierSelected
        }
    }
}
