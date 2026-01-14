//
//  AuthView.swift
//  Habitum
//
//  Main authentication view with login/register toggle
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var isShowingLogin = true
    @State private var animateBackground = false

    var body: some View {
        ZStack {
            // Background gradient
            backgroundGradient

            ScrollView {
                VStack(spacing: 32) {
                    // Logo and title
                    headerSection

                    // Auth form
                    if isShowingLogin {
                        LoginView(isShowingLogin: $isShowingLogin)
                    } else {
                        RegisterView(isShowingLogin: $isShowingLogin)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 40)
            }
        }
        .alert(
            "Notice",
            isPresented: $authViewModel.showError,
            actions: {
                Button("OK", role: .cancel) {}
            },
            message: {
                Text(authViewModel.errorMessage ?? "")
            }
        )
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 16) {
            // App icon/logo
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.habitumAccent, .habitumAccent.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundColor(.white)
            }
            .shadow(color: .habitumAccent.opacity(0.4), radius: 20, x: 0, y: 10)

            VStack(spacing: 8) {
                Text("Habitum")
                    .font(.custom("Georgia", size: 36))
                    .fontWeight(.bold)
                    .foregroundColor(.habitumTextPrimary)

                Text(isShowingLogin
                    ? String(localized: "Welcome back")
                    : String(localized: "Create your account"))
                    .font(.subheadline)
                    .foregroundColor(.habitumTextSecondary)
            }
        }
        .padding(.bottom, 20)
    }

    // MARK: - Background
    private var backgroundGradient: some View {
        ZStack {
            Color.habitumBackground
                .ignoresSafeArea()

            // Subtle gradient orbs
            GeometryReader { geometry in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.habitumAccent.opacity(0.15), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(
                        x: animateBackground ? -50 : -100,
                        y: animateBackground ? -100 : -50
                    )
                    .blur(radius: 60)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.purple.opacity(0.1), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 300, height: 300)
                    .offset(
                        x: geometry.size.width - 100,
                        y: geometry.size.height - 200
                    )
                    .blur(radius: 40)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                animateBackground = true
            }
        }
    }
}

// MARK: - Preview
#Preview {
    AuthView()
        .environmentObject(AuthViewModel())
}
