import SwiftUI

struct PrivacyPolicyView: View {
    @StateObject private var viewModel = PrivacyPolicyViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            NavHeader(title: "Privacy Policy", back: { dismiss() }) {
                BubbleButton(symbol: "arrow.clockwise", action: viewModel.reload)
            }
            progressBar
            ZStack {
                paper
                if viewModel.failed {
                    failure
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                } else if viewModel.isLoading && viewModel.progress < 0.3 {
                    loader
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var progressBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.plumLine.opacity(0.5))
                Capsule()
                    .fill(Palette.gold)
                    .frame(width: proxy.size.width * viewModel.progress)
                    .shadow(color: .gold.opacity(0.6), radius: 6)
            }
        }
        .frame(height: 4)
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .opacity(viewModel.isLoading ? 1 : 0)
    }

    private var paper: some View {
        PolicyWebView(
            url: viewModel.url,
            reloadToken: viewModel.reloadToken,
            onStart: viewModel.began,
            onProgress: viewModel.update(progress:),
            onFinish: viewModel.finished,
            onFail: viewModel.fail
        )
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.gold.opacity(0.5), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 16, y: 8)
        .opacity(viewModel.failed ? 0 : 1)
    }

    private var loader: some View {
        VStack(spacing: 14) {
            Image(.elementSeal)
                .resizable()
                .scaledToFit()
                .frame(width: 72, height: 72)
                .rotationEffect(.degrees(viewModel.progress * 360))
            Text("Unfolding the fine print")
                .font(.fredoka(18, .semibold))
                .foregroundStyle(Color.ink)
        }
    }

    private var failure: some View {
        EmptyStateView(
            art: .elementSnowflake,
            title: "The page got snowed in",
            message: "We couldn’t reach the policy right now. Check your connection and try once more.",
            actionTitle: "Try again",
            action: viewModel.reload
        )
    }
}
