import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel: OnboardingViewModel
    @State private var swing = false

    init(onFinish: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: OnboardingViewModel(onFinish: onFinish))
    }

    var body: some View {
        ZStack {
            ScreenBackground()
            glow
            SnowfallView(count: 34, speed: 0.6)
            VStack(spacing: 0) {
                topBar
                pager
                bottomPanel
            }
        }
        .onAppear { swing = true }
    }

    private var glow: some View {
        Circle()
            .fill(viewModel.page.glow.opacity(0.35))
            .frame(width: 420, height: 420)
            .blur(radius: 90)
            .offset(y: -150)
            .animation(.easeInOut(duration: 0.6), value: viewModel.index)
            .allowsHitTesting(false)
    }

    private var topBar: some View {
        HStack {
            Text("ReadyHang")
                .font(.fredoka(22, .bold))
                .foregroundStyle(Palette.gold)
            Spacer()
            if !viewModel.isLast {
                Button(action: viewModel.skip) {
                    Text("Skip")
                        .font(.nunito(16, .heavy))
                        .foregroundStyle(Color.mist)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.plumCard.opacity(0.7)))
                }
                .buttonStyle(PressStyle(scale: 0.92))
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .frame(height: 60)
    }

    private var pager: some View {
        TabView(selection: $viewModel.index) {
            ForEach(viewModel.pages) { page in
                pageView(page)
                    .tag(page.id)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 10)
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Palette.gold)
                    .frame(width: 2, height: 46)
                Image(page.art)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 260, maxHeight: 240)
                    .shadow(color: page.glow.opacity(0.5), radius: 30, y: 12)
            }
            .rotationEffect(.degrees(swing ? 3 : -3), anchor: .top)
            .animation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true), value: swing)
            Spacer(minLength: 20)
            VStack(spacing: 12) {
                Text(page.eyebrow.uppercased())
                    .font(.nunito(13, .heavy))
                    .tracking(2)
                    .foregroundStyle(Color.gold)
                Text(page.title)
                    .font(.fredoka(36, .bold))
                    .foregroundStyle(Color.cream)
                    .multilineTextAlignment(.center)
                Text(page.message)
                    .font(.nunito(17, .semibold))
                    .foregroundStyle(Color.mist)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 30)
            Spacer(minLength: 10)
        }
    }

    private var bottomPanel: some View {
        VStack(spacing: 22) {
            GarlandIndicator(count: viewModel.pages.count, index: viewModel.index)
            Button(action: viewModel.next) {
                HStack(spacing: 10) {
                    Text(viewModel.primaryTitle)
                    Image(systemName: viewModel.isLast ? "bell.badge" : "arrow.right")
                }
            }
            .buttonStyle(CandyButtonStyle())
            .disabled(viewModel.isAsking)
            if viewModel.isLast {
                Button(action: viewModel.finishQuietly) {
                    Text("Maybe later")
                        .font(.nunito(16, .heavy))
                        .foregroundStyle(Color.mist)
                        .padding(.vertical, 6)
                }
                .buttonStyle(PressStyle())
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 24)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: viewModel.isLast)
    }
}

struct GarlandIndicator: View {
    let count: Int
    let index: Int

    private let colors: [Color] = [.berry, .gold, .grape, .frost]

    var body: some View {
        HStack(spacing: 18) {
            ForEach(0..<count, id: \.self) { item in
                let on = item <= index
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(Palette.gold)
                        .frame(width: 7, height: 5)
                    Capsule()
                        .fill(on ? colors[item % colors.count] : Color.plumLine)
                        .frame(width: item == index ? 16 : 11, height: item == index ? 24 : 16)
                        .shadow(color: on ? colors[item % colors.count].opacity(0.8) : .clear, radius: 8)
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: index)
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 22)
        .background(
            Capsule()
                .fill(Color.plumDeep.opacity(0.6))
        )
    }
}
