//
//  AuthViewModel.swift
//  Habitum
//
//  ViewModel for authentication state and actions
//

import Foundation
import Combine
import SwiftUI
import AuthenticationServices
import CryptoKit

@MainActor
final class AuthViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var currentProfile: Profile?
    @Published var errorMessage: String?
    @Published var showError = false

    // Form fields
    @Published var email = ""
    @Published var password = ""
    @Published var name = ""
    @Published var confirmPassword = ""

    // MARK: - Private Properties
    private let authService = AuthService.shared
    private var currentNonce: String?

    // MARK: - Initialization
    init() {
        Task {
            await checkSession()
        }
    }

    // MARK: - Computed Properties

    var userName: String {
        currentProfile?.name ?? String(localized: "User")
    }

    var avatarUrl: String? {
        currentProfile?.avatarUrl
    }

    var userId: UUID? {
        authService.userId
    }

    var isValidEmail: Bool {
        let emailRegex = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return email.range(of: emailRegex, options: .regularExpression) != nil
    }

    var isValidPassword: Bool {
        password.count >= 6
    }

    var canSignIn: Bool {
        isValidEmail && isValidPassword
    }

    var canSignUp: Bool {
        isValidEmail && isValidPassword && !name.isEmpty && password == confirmPassword
    }

    // MARK: - Session

    func checkSession() async {
        await authService.checkSession()
        isAuthenticated = authService.isAuthenticated
        currentProfile = authService.currentProfile

        // Force refresh profile if authenticated but profile is nil
        if isAuthenticated && currentProfile == nil {
            await authService.fetchProfile()
            currentProfile = authService.currentProfile
        }
    }

    // MARK: - Email/Password Auth

    func signIn() async {
        guard canSignIn else { return }

        isLoading = true
        errorMessage = nil
        showEmailNotVerified = false

        do {
            try await authService.signIn(email: email, password: password)
            isAuthenticated = true
            // Force refresh profile
            await authService.fetchProfile()
            currentProfile = authService.currentProfile
            clearForm()
        } catch {
            // TODO: Re-enable email verification check for production
            // if case AuthError.emailNotVerified = error {
            //     showEmailNotVerified = true
            //     errorMessage = String(localized: "Please verify your email address before signing in. Check your inbox for a verification email.")
            // } else {
                handleError(error)
            // }
        }

        isLoading = false
    }

    func signUp() async {
        guard canSignUp else { return }

        isLoading = true
        errorMessage = nil

        do {
            try await authService.signUp(email: email, password: password, name: name)
            isAuthenticated = true
            // Force refresh profile after signup
            await authService.fetchProfile()
            currentProfile = authService.currentProfile
            clearForm()
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    func signOut() async {
        isLoading = true

        do {
            try await authService.signOut()
            isAuthenticated = false
            currentProfile = nil
            clearForm()
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    // MARK: - Apple Sign In

    func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) async {
        switch result {
        case .success(let authorization):
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let identityToken = appleIDCredential.identityToken,
                  let idTokenString = String(data: identityToken, encoding: .utf8),
                  let nonce = currentNonce else {
                handleError(AuthError.signInFailed("Invalid Apple credentials"))
                return
            }

            isLoading = true

            do {
                try await authService.signInWithApple(idToken: idTokenString, nonce: nonce)
                isAuthenticated = true
                currentProfile = authService.currentProfile
            } catch {
                handleError(error)
            }

            isLoading = false

        case .failure(let error):
            // Don't show error if user cancelled
            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                handleError(error)
            }
        }
    }

    func prepareAppleSignInRequest(_ request: ASAuthorizationAppleIDRequest) {
        let nonce = randomNonceString()
        currentNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)
    }

    // MARK: - Google Sign In
    // Note: Google Sign In requires additional setup with GoogleSignIn SDK
    // This is a placeholder for the implementation

    func signInWithGoogle() async {
        // Implementation requires GoogleSignIn SDK
        // Will be configured in a separate setup step
    }

    // MARK: - Password Reset

    func resetPassword() async {
        guard isValidEmail else {
            errorMessage = String(localized: "Please enter a valid email address")
            showError = true
            return
        }

        isLoading = true

        do {
            try await authService.resetPassword(email: email)
            errorMessage = String(localized: "Password reset email sent. Please check your inbox.")
            showError = true
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    // MARK: - Email Verification

    @Published var showEmailNotVerified = false

    func resendVerificationEmail() async {
        guard isValidEmail else {
            errorMessage = String(localized: "Please enter a valid email address")
            showError = true
            return
        }

        isLoading = true

        do {
            try await authService.resendVerificationEmail(email: email)
            errorMessage = String(localized: "Verification email sent! Please check your inbox and click the link to verify your email.")
            showError = true
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    // MARK: - Profile

    func updateName(_ newName: String) async {
        guard !newName.isEmpty else { return }

        isLoading = true

        do {
            try await authService.updateProfile(name: newName)
            currentProfile = authService.currentProfile
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    // MARK: - Helpers

    private func clearForm() {
        email = ""
        password = ""
        name = ""
        confirmPassword = ""
    }

    private func handleError(_ error: Error) {
        errorMessage = error.localizedDescription
        showError = true
    }

    // MARK: - Apple Sign In Helpers

    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        if errorCode != errSecSuccess {
            fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
        }

        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")

        let nonce = randomBytes.map { byte in
            charset[Int(byte) % charset.count]
        }

        return String(nonce)
    }

    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashString = hashedData.compactMap {
            String(format: "%02x", $0)
        }.joined()

        return hashString
    }
}
