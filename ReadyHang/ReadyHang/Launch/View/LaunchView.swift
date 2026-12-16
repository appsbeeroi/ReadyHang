import SwiftUI

struct LaunchView: View {
    @StateObject private var viewModel = LaunchViewModel()
    @Environment(\.railTight) private var tight

    var body: some View {
        ZStack {
            switch viewModel.lane {
            case .page:
                PressReader(glass: viewModel.glass)
            case .preparing:
                if !viewModel.holding {
                    splash
                        .transition(.opacity.combined(with: .scale(scale: 1.08)))
                }
            case .native:
                native
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
            if viewModel.holding {
                splash
                    .transition(.opacity)
            }
        }
        .background(Color.plumNight.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .animation(.spring(response: 0.7, dampingFraction: 0.86), value: viewModel.lane)
        .animation(.spring(response: 0.7, dampingFraction: 0.86), value: viewModel.holding)
        .animation(.easeInOut(duration: 0.7), value: viewModel.phase)
        .task {
            await viewModel.start()
        }
    }

    @ViewBuilder
    private var native: some View {
        switch viewModel.phase {
        case .loading, .onboarding:
            OnboardingView(onFinish: viewModel.finishOnboarding)
        case .main:
            MainTabView()
        }
    }

    private var splash: some View {
        ZStack {
            ScreenBackground(image: .backgroundLaunch)
            SnowfallView(count: 54, speed: 0.8)
            VStack(spacing: 0) {
                Spacer()
                brand
                loader
                    .padding(.top, tight ? 24 : 34)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, tight ? 40 : 54)
        }
    }

    private var brand: some View {
        VStack(spacing: 10) {
            Text("ReadyHang")
                .font(.fredoka(tight ? 46 : 56, .bold))
                .foregroundStyle(Palette.gold)
                .shadow(color: Color.berry.opacity(0.55), radius: 18, y: 6)
            Text(viewModel.subtitle)
                .font(.nunito(18, .bold))
                .foregroundStyle(Color.cream.opacity(0.9))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .offset(y: viewModel.revealed ? 0 : 34)
        .opacity(viewModel.revealed ? 1 : 0)
    }

    private var loader: some View {
        VStack(spacing: 14) {
            GarlandLoader(count: viewModel.bulbCount, lit: viewModel.litBulbs)
                .frame(height: tight ? 54 : 64)
            Capsule()
                .fill(Color.plumLine.opacity(0.5))
                .frame(width: 180, height: 5)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(Palette.gold)
                        .frame(width: 180 * CGFloat(viewModel.progress), height: 5)
                }
            Text(viewModel.line)
                .font(.nunito(15, .heavy))
                .foregroundStyle(Color.mist)
                .contentTransition(.opacity)
                .id(viewModel.line)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
        .opacity(viewModel.revealed ? 1 : 0)
    }
}
