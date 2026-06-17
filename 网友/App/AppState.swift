import Foundation
import SwiftUI
import Combine

@MainActor
class AppState: ObservableObject {
    // MARK: - Published Properties

    @Published var authState: AuthState = .unknown
    @Published var currentUser: User?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Private Properties

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init() {
        checkAuthState()
    }

    // MARK: - Auth Methods

    func checkAuthState() {
        // TODO: Check Firebase auth state
        // For now, simulate checking auth
        isLoading = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.isLoading = false
            // Default to unauthenticated for new app
            self?.authState = .unauthenticated
        }
    }

    func signInWithWeChat(code: String) async throws {
        isLoading = true
        errorMessage = nil

        do {
            // TODO: Implement actual WeChat login with Firebase
            // 1. Send code to Cloud Function
            // 2. Get Firebase custom token
            // 3. Sign in with custom token
            // 4. Check if user needs onboarding

            // For now, simulate successful login
            try await Task.sleep(nanoseconds: 1_000_000_000)

            // Simulate new user needing onboarding
            authState = .needsOnboarding
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = "登录失败，请重试"
            throw error
        }
    }

    func completeOnboarding(user: User) {
        currentUser = user
        authState = .authenticated
    }

    func signOut() {
        // TODO: Sign out from Firebase
        currentUser = nil
        authState = .unauthenticated
    }

    func updateUser(_ user: User) {
        currentUser = user
        // TODO: Save to Firestore
    }

    // MARK: - Error Handling

    func clearError() {
        errorMessage = nil
    }

    func showError(_ message: String) {
        errorMessage = message
    }
}

// MARK: - Preview Support

extension AppState {
    static var preview: AppState {
        let state = AppState()
        state.authState = .authenticated
        state.currentUser = .preview
        return state
    }

    static var previewUnauthenticated: AppState {
        let state = AppState()
        state.authState = .unauthenticated
        return state
    }

    static var previewOnboarding: AppState {
        let state = AppState()
        state.authState = .needsOnboarding
        return state
    }
}
