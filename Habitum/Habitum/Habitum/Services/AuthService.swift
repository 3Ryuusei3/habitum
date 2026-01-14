//
//  AuthService.swift
//  Habitum
//
//  Service for handling authentication with Supabase
//

import Foundation
import Combine
import Supabase
import AuthenticationServices

enum AuthError: LocalizedError {
    case signInFailed(String)
    case signUpFailed(String)
    case signOutFailed(String)
    case userNotFound
    case invalidCredentials
    case emailNotVerified
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .signInFailed(let message):
            return String(localized: "Sign in failed: \(message)")
        case .signUpFailed(let message):
            return String(localized: "Sign up failed: \(message)")
        case .signOutFailed(let message):
            return String(localized: "Sign out failed: \(message)")
        case .userNotFound:
            return String(localized: "User not found")
        case .invalidCredentials:
            return String(localized: "Invalid email or password")
        case .emailNotVerified:
            return String(localized: "Please verify your email address")
        case .unknown(let message):
            return String(localized: "An error occurred: \(message)")
        }
    }
}

@MainActor
final class AuthService: ObservableObject {
    static let shared = AuthService()

    private let client = SupabaseConfig.client

    @Published var currentUser: User?
    @Published var currentProfile: Profile?
    @Published var isAuthenticated = false
    @Published var isLoading = false

    private init() {
        Task {
            await checkSession()
        }
    }

    // MARK: - Session Management

    func checkSession() async {
        do {
            let session = try await client.auth.session
            currentUser = session.user
            isAuthenticated = true
            await fetchProfile()
        } catch {
            currentUser = nil
            currentProfile = nil
            isAuthenticated = false
        }
    }

    // MARK: - Email/Password Authentication

    func signIn(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }

        do {
            let session = try await client.auth.signIn(
                email: email,
                password: password
            )
            currentUser = session.user
            isAuthenticated = true
            await fetchProfile()
        } catch {
            // TODO: Re-enable email verification check for production
            // Check if error is about email not confirmed
            // let errorMessage = error.localizedDescription.lowercased()
            // if errorMessage.contains("email not confirmed") ||
            //    errorMessage.contains("email_not_confirmed") ||
            //    errorMessage.contains("not verified") {
            //     throw AuthError.emailNotVerified
            // }
            throw AuthError.signInFailed(error.localizedDescription)
        }
    }

    func signUp(email: String, password: String, name: String) async throws {
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await client.auth.signUp(
                email: email,
                password: password,
                data: ["name": .string(name)]
            )

            currentUser = response.user
            isAuthenticated = true
            await fetchProfile()
        } catch {
            throw AuthError.signUpFailed(error.localizedDescription)
        }
    }

    func signOut() async throws {
        isLoading = true
        defer { isLoading = false }

        do {
            try await client.auth.signOut()
            currentUser = nil
            currentProfile = nil
            isAuthenticated = false
        } catch {
            throw AuthError.signOutFailed(error.localizedDescription)
        }
    }

    // MARK: - Apple Sign In

    func signInWithApple(idToken: String, nonce: String) async throws {
        isLoading = true
        defer { isLoading = false }

        do {
            let session = try await client.auth.signInWithIdToken(
                credentials: .init(
                    provider: .apple,
                    idToken: idToken,
                    nonce: nonce
                )
            )
            currentUser = session.user
            isAuthenticated = true
            await fetchProfile()
        } catch {
            throw AuthError.signInFailed(error.localizedDescription)
        }
    }

    // MARK: - Google Sign In

    func signInWithGoogle(idToken: String, accessToken: String) async throws {
        isLoading = true
        defer { isLoading = false }

        do {
            let session = try await client.auth.signInWithIdToken(
                credentials: .init(
                    provider: .google,
                    idToken: idToken,
                    accessToken: accessToken
                )
            )
            currentUser = session.user
            isAuthenticated = true
            await fetchProfile()
        } catch {
            throw AuthError.signInFailed(error.localizedDescription)
        }
    }

    // MARK: - Password Reset

    func resetPassword(email: String) async throws {
        do {
            try await client.auth.resetPasswordForEmail(email)
        } catch {
            throw AuthError.unknown(error.localizedDescription)
        }
    }

    // MARK: - Email Verification

    func resendVerificationEmail(email: String) async throws {
        do {
            try await client.auth.resend(
                email: email,
                type: .signup
            )
        } catch {
            throw AuthError.unknown(error.localizedDescription)
        }
    }

    // MARK: - Profile Management

    func fetchProfile() async {
        guard let userId = currentUser?.id else { return }

        do {
            let profile: Profile = try await client
                .from(SupabaseTable.profiles)
                .select()
                .eq("id", value: userId)
                .single()
                .execute()
                .value

            currentProfile = profile
        } catch {
            print("Error fetching profile: \(error)")
        }
    }

    func updateProfile(name: String) async throws {
        guard let userId = currentUser?.id else {
            throw AuthError.userNotFound
        }

        let update = ProfileUpdateDTO(name: name)

        try await client
            .from(SupabaseTable.profiles)
            .update(update)
            .eq("id", value: userId)
            .execute()

        await fetchProfile()
    }

    // MARK: - Helpers

    var userId: UUID? {
        currentUser?.id
    }

    var userName: String {
        currentProfile?.name ?? String(localized: "User")
    }
}
