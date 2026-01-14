//
//  LoginView.swift
//  Habitum
//
//  Login form view
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Binding var isShowingLogin: Bool
    @State private var showForgotPassword = false

    var body: some View {
        VStack(spacing: 24) {
            // Form fields
            formFields

            // Email not verified banner (commented for development)
            // if authViewModel.showEmailNotVerified {
            //     emailNotVerifiedBanner
            // }

            // Forgot password
            forgotPasswordButton

            // Sign in button
            signInButton

            // Divider
            dividerSection

            // Social sign in
            socialSignInButtons

            // Switch to register
            switchToRegister
        }
    }

    // MARK: - Form Fields
    private var formFields: some View {
        VStack(spacing: 16) {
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
                        String(localized: "Enter your password"),
                        text: $authViewModel.password
                    )
                    .textContentType(.password)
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
        }
    }

    // MARK: - Forgot Password
    private var forgotPasswordButton: some View {
        HStack {
            Spacer()
            Button {
                showForgotPassword = true
            } label: {
                Text("Forgot password?")
                    .font(.subheadline)
                    .foregroundColor(.habitumAccent)
            }
        }
        .alert(
            String(localized: "Reset Password"),
            isPresented: $showForgotPassword
        ) {
            TextField(String(localized: "Email"), text: $authViewModel.email)
            Button(String(localized: "Cancel"), role: .cancel) {}
            Button(String(localized: "Send Reset Link")) {
                Task {
                    await authViewModel.resetPassword()
                }
            }
        } message: {
            Text("Enter your email address and we'll send you a link to reset your password.")
        }
    }

    // MARK: - Sign In Button
    private var signInButton: some View {
        Button {
            Task {
                await authViewModel.signIn()
            }
        } label: {
            HStack(spacing: 8) {
                if authViewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Sign In")
                        .fontWeight(.semibold)
                }
            }
            .primaryButtonStyle()
        }
        .disabled(!authViewModel.canSignIn || authViewModel.isLoading)
        .opacity(authViewModel.canSignIn ? 1 : 0.6)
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
            SignInWithAppleButton(.signIn) { request in
                authViewModel.prepareAppleSignInRequest(request)
            } onCompletion: { result in
                Task {
                    await authViewModel.handleAppleSignIn(result)
                }
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            // Google Sign In (placeholder - needs SDK)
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

    // MARK: - Email Not Verified Banner
    private var emailNotVerifiedBanner: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "envelope.badge.fill")
                    .foregroundColor(.habitumWarning)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 4) {
                    Text(String(localized: "Email Not Verified"))
                        .font(.headline)
                        .foregroundColor(.habitumTextPrimary)

                    Text(String(localized: "Please check your inbox and click the verification link."))
                        .font(.caption)
                        .foregroundColor(.habitumTextSecondary)
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.habitumWarning.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.habitumWarning.opacity(0.3), lineWidth: 1)
            )

            Button {
                Task {
                    await authViewModel.resendVerificationEmail()
                }
            } label: {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text(String(localized: "Resend Verification Email"))
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.habitumWarning)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.habitumWarning.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .disabled(authViewModel.isLoading)
        }
    }

    // MARK: - Switch to Register
    private var switchToRegister: some View {
        HStack(spacing: 4) {
            Text("Don't have an account?")
                .foregroundColor(.habitumTextSecondary)

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isShowingLogin = false
                }
            } label: {
                Text("Sign Up")
                    .fontWeight(.semibold)
                    .foregroundColor(.habitumAccent)
            }
        }
        .font(.subheadline)
        .padding(.top, 8)
    }
}

// MARK: - Preview
#Preview {
    LoginView(isShowingLogin: .constant(true))
        .environmentObject(AuthViewModel())
        .padding()
        .background(Color.habitumBackground)
}
