import SwiftUI

@main
struct WangYouApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
    }
}

// MARK: - Root View

struct RootView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            switch appState.authState {
            case .unknown:
                LaunchScreen()

            case .unauthenticated:
                WelcomeScreen()

            case .needsOnboarding:
                OnboardingFlow()

            case .authenticated:
                MainTabView()
            }
        }
        .animation(.easeInOut, value: appState.authState)
    }
}

// MARK: - Launch Screen

struct LaunchScreen: View {
    var body: some View {
        ZStack {
            Color.accentColor
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "tennis.racket")
                    .font(.system(size: 80))
                    .foregroundColor(.white)

                Text("网友")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
            }
        }
    }
}

// MARK: - Preview

#Preview("Root View") {
    RootView()
        .environmentObject(AppState.preview)
}

#Preview("Launch Screen") {
    LaunchScreen()
}
