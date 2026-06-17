import SwiftUI

struct WelcomeScreen: View {
    @EnvironmentObject var appState: AppState
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Logo and tagline
            VStack(spacing: 24) {
                Image(systemName: "tennis.racket")
                    .font(.system(size: 80))
                    .foregroundColor(.accentColor)

                VStack(spacing: 8) {
                    Text("网友")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("找到同等水平的球友")
                        .font(.title3)
                        .foregroundColor(.textSecondary)
                }
            }

            Spacer()

            // Features
            VStack(spacing: 16) {
                FeatureRow(
                    icon: "person.2.fill",
                    title: "智能匹配",
                    description: "基于水平评估，找到最合适的对手"
                )

                FeatureRow(
                    icon: "mappin.and.ellipse",
                    title: "附近球场",
                    description: "发现周边球场，快速约球"
                )

                FeatureRow(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "水平追踪",
                    description: "记录比赛，见证进步"
                )
            }
            .padding(.horizontal, 24)

            Spacer()

            // Login button
            VStack(spacing: 16) {
                WeChatLoginButton(isLoading: isLoading) {
                    loginWithWeChat()
                }

                Text("登录即表示同意")
                    .foregroundColor(.textTertiary)
                +
                Text("服务协议")
                    .foregroundColor(.accentColor)
                +
                Text("和")
                    .foregroundColor(.textTertiary)
                +
                Text("隐私政策")
                    .foregroundColor(.accentColor)
            }
            .font(.caption)
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .background(Color.backgroundPrimary)
    }

    private func loginWithWeChat() {
        isLoading = true

        // Simulate WeChat login
        // In production, this would call WeChatAuthManager
        Task {
            do {
                // Simulate network delay
                try await Task.sleep(nanoseconds: 1_500_000_000)

                await MainActor.run {
                    isLoading = false
                    appState.authState = .needsOnboarding
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    appState.showError("登录失败，请重试")
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 44, height: 44)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(12)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            Spacer()
        }
    }
}

// MARK: - Preview

#Preview {
    WelcomeScreen()
        .environmentObject(AppState.previewUnauthenticated)
}
