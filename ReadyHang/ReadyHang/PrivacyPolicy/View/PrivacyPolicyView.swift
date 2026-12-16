import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var glass = PressGlass(backdrop: .white)

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack {
                PressPane(glass: glass)
                    .ignoresSafeArea(edges: .bottom)
                if !glass.settled && !glass.failed {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.black)
                        .controlSize(.large)
                }
            }
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            glass.open(StarchTuning.board)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button {
                HapticService.tap()
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.black)
            }
            Text("Privacy Policy")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.black)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color.white)
    }
}
