//
//  RegisterView.swift
//  Habitum
//
//  Registration form view
//

import SwiftUI
import AuthenticationServices

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Binding var isShowingLogin: Bool

    var body: some View {
        VStack(spacing: 24) {
            // Form fields
            formFields

            // Sign up button
            signUpButton

            // Divider
            dividerSection

            // Social sign in
            socialSignInButtons

            // Switch to login
            switchToLogin

            // Terms
            termsText
        }
    }

    // MARK: - Form Fields
    private var formFields: some View {
        VStack(spacing: 16) {
            // Name
            VStack(alignment: .leading, spacing: 8) {
                Text("Name")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.habitumTextSecondary)

                HStack(spacing: 12) {
                    Image(systemName: "person")
                        .foregroundColor(.habitumTextSecondary)
                        .frame(width: 20)

                    TextField(
                        String(localized: "Your name"),
                        text: $authViewModel.name
                    )
                    .textContentType(.name)
                    .autocapitalization(.words)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.habitumCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.habitumTextSecondary.opacity(0.2), lineWidth: 1)
                )
            }

            // Email
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.habitumTextSecondary)

                HStack(spacing: 12) {
                    Image(systemName: "envelope")
                        .foregroundColor(.habitumTextSecondary)
                        .frame(width: 20)

                    TextField(
                        String(localized: "your@email.com"),
                        text: $authViewModel.email
                    )
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.habitumCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.habitumTextSecondary.opacity(0.2), lineWidth: 1)
                )
            }

            // Password
            VStack(alignment: .leading, spacing: 8) {
                Text("Password")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.habitumTextSecondary)

                HStack(spacing: 12) {
                    Image(systemName: "lock")
                        .foregroundColor(.habitumTextSecondary)
                        .frame(width: 20)

                    SecureField(
                        String(localized: "At least 6 characters"),
                        text: $authViewModel.password
                    )
                    .textContentType(.newPassword)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.habitumCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.habitumTextSecondary.opacity(0.2), lineWidth: 1)
                )
            }

            // Confirm Password
            VStack(alignment: .leading, spacing: 8) {
                Text("Confirm Password")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.habitumTextSecondary)

                HStack(spacing: 12) {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.habitumTextSecondary)
                        .frame(width: 20)

                    SecureField(
                        String(localized: "Repeat password"),
                        text: $authViewModel.confirmPassword
                    )
                    .textContentType(.newPassword)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.habitumCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(passwordsMatch ? Color.habitumTextSecondary.opacity(0.2) : Color.habitumError.opacity(0.5), lineWidth: 1)
                )

                // Password match indicator
                if !authViewModel.confirmPassword.isEmpty && !passwordsMatch {
                    Text("Passwords don't match")
                        .font(.caption)
                        .foregroundColor(.habitumError)
                }
            }
        }
    }

    private var passwordsMatch: Bool {
        authViewModel.confirmPassword.isEmpty || authViewModel.password == authViewModel.confirmPassword
    }

    // MARK: - Sign Up Button
    private var signUpButton: some View {
        Button {
            Task {
                await authViewModel.signUp()
            }
        } label: {
            HStack(spacing: 8) {
                if authViewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Create Account")
                        .fontWeight(.semibold)
                }
            }
            .primaryButtonStyle()
        }
        .disabled(!authViewModel.canSignUp || authViewModel.isLoading)
        .opacity(authViewModel.canSignUp ? 1 : 0.6)
    }

    // MARK: - Divider
    private var dividerSection: some View {
        HStack(spacing: 16) {
            Rectangle()
                .fill(Color.habitumTextSecondary.opacity(0.3))
                .frame(height: 1)

            Text("or continue with")
                .font(.caption)
                .foregroundColor(.habitumTextSecondary)

            Rectangle()
                .fill(Color.habitumTextSecondary.opacity(0.3))
                .frame(height: 1)
        }
    }

    // MARK: - Social Sign In
    private var socialSignInButtons: some View {
        VStack(spacing: 12) {
            // Apple Sign In
            SignInWithAppleButton(.signUp) { request in
                authViewModel.prepareAppleSignInRequest(request)
            } onCompletion: { result in
                Task {
                    await authViewModel.handleAppleSignIn(result)
                }
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            // Google Sign In
            Button {
                Task {
                    await authViewModel.signInWithGoogle()
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "g.circle.fill")
                        .font(.title2)
                    Text("Continue with Google")
                        .fontWeight(.medium)
                }
                .foregroundColor(.habitumTextPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.habitumCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.habitumTextSecondary.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }

    // MARK: - Switch to Login
    private var switchToLogin: some View {
        HStack(spacing: 4) {
            Text("Already have an account?")
                .foregroundColor(.habitumTextSecondary)

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isShowingLogin = true
                }
            } label: {
                Text("Sign In")
                    .fontWeight(.semibold)
                    .foregroundColor(.habitumAccent)
            }
        }
        .font(.subheadline)
        .padding(.top, 8)
    }

    // MARK: - Terms
    private var termsText: some View {
        Text("By creating an account, you agree to our Terms of Service and Privacy Policy.")
            .font(.caption)
            .foregroundColor(.habitumTextSecondary)
            .multilineTextAlignment(.center)
            .padding(.top, 8)
    }
}

// MARK: - Preview
#Preview {
    RegisterView(isShowingLogin: .constant(false))
        .environmentObject(AuthViewModel())
        .padding()
        .background(Color.habitumBackground)
}
