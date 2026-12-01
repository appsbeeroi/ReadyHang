import SwiftUI

struct LaunchView: View {
    @StateObject private var viewModel = LaunchViewModel()

    var body: some View {
        ZStack {
            switch viewModel.phase {
            case .loading:
                splash
                    .transition(.opacity.combined(with: .scale(scale: 1.08)))
            case .onboarding:
                OnboardingView(onFinish: viewModel.finishOnboarding)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            case .main:
                MainTabView()
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .background(Color.plumNight.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .task {
            await viewModel.start()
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
                    .padding(.top, 34)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 54)
        }
    }

    private var brand: some View {
        VStack(spacing: 10) {
            Text("ReadyHang")
                .font(.fredoka(56, .bold))
                .foregroundStyle(Palette.gold)
                .shadow(color: Color.berry.opacity(0.55), radius: 18, y: 6)
            Text("Every ticket, right on time")
                .font(.nunito(18, .bold))
                .foregroundStyle(Color.cream.opacity(0.9))
                .multilineTextAlignment(.center)
        }
        .offset(y: viewModel.revealed ? 0 : 34)
        .opacity(viewModel.revealed ? 1 : 0)
    }

    private var loader: some View {
        VStack(spacing: 14) {
            GarlandLoader(count: viewModel.bulbCount, lit: viewModel.litBulbs)
                .frame(height: 64)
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
