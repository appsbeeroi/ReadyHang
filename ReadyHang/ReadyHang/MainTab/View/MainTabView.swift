import SwiftUI

struct MainTabView: View {
    @StateObject private var viewModel = MainTabViewModel()

    var body: some View {
        ZStack(alignment: .bottom) {
            content
            barFade
            HangerTabBar(selected: viewModel.tab, swing: viewModel.swingKick, onSelect: viewModel.select)
                .padding(.bottom, 4)
        }
        .ignoresSafeArea(.keyboard)
        .overlay(alignment: .top) {
            toast
        }
        .overlay {
            DialogOverlay(config: viewModel.dialog, dismiss: viewModel.dismissDialog)
        }
    }

    private var content: some View {
        ZStack {
            ScreenBackground()
            screen(viewModel.tab)
                .id(viewModel.tab)
                .transition(.hangerSwing(viewModel.direction))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: 76)
        }
    }

    private var barFade: some View {
        LinearGradient(
            colors: [Color.plumNight.opacity(0), Color.plumNight.opacity(0.85), Color.plumNight],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: 110)
        .ignoresSafeArea(edges: .bottom)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func screen(_ tab: AppTab) -> some View {
        switch tab {
        case .rail: RailView()
        case .days: DaysView()
        case .shops: ShopsView()
        case .kept: KeptView()
        case .atelier: AtelierView()
        }
    }

    @ViewBuilder
    private var toast: some View {
        if let toast = viewModel.toast {
            ToastBar(toast: toast, close: viewModel.dismissToast)
                .padding(.top, 6)
                .transition(.move(edge: .top).combined(with: .opacity))
                .id(toast.id)
        }
    }
}
