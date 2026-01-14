//
//  HomeView.swift
//  Habitum
//
//  Main home view with greeting, day selector, and habit list
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with greeting
                    headerSection

                    // Day summary
                    summarySection

                    // Day selector
                    DaySelectorView(selectedDate: $habitsViewModel.selectedDate)
                        .environmentObject(habitsViewModel)

                    // Habits list
                    habitsSection
                }
                .padding(.top, 30) // More space at top
                .padding(.bottom, 120)
            }
            .background(Color.habitumBackground)
            .navigationBarHidden(true)
            .refreshable {
                await habitsViewModel.loadData()
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .task {
            if authViewModel.isAuthenticated {
                await authViewModel.checkSession()
            }
        }
    }

    // MARK: - Header Section
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                // Date
                Text(dateHeaderText)
                    .font(.subheadline)
                    .foregroundColor(.habitumTextSecondary)

                // Greeting
                VStack(alignment: .leading, spacing: 0) {
                    Text(Date().greeting)
                        .font(.custom("Georgia", size: 28))
                        .foregroundColor(.habitumTextPrimary)

                    Text(authViewModel.userName + ".")
                        .font(.custom("Georgia", size: 28))
                        .fontWeight(.bold)
                        .foregroundColor(.habitumTextPrimary)
                }
            }

            Spacer()

            // Settings button with progress ring
            Button(action: {
                showSettings = true
            }) {
                ZStack {
                    // Progress ring background
                    Circle()
                        .stroke(Color.habitumTextSecondary.opacity(0.2), lineWidth: 3)
                        .frame(width: 44, height: 44)

                    // Progress ring fill
                    let completionPercentage = habitsViewModel.completionPercentage
                    Circle()
                        .trim(from: 0, to: completionPercentage)
                        .stroke(
                            Color.habitumPrimary,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 44, height: 44)
                        .rotationEffect(.degrees(-90))

                    // Avatar or icon
                    if let avatarUrl = authViewModel.avatarUrl, !avatarUrl.isEmpty {
                        AsyncImage(url: URL(string: avatarUrl)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Image(systemName: "person.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.habitumTextSecondary)
                        }
                        .frame(width: 38, height: 38)
                        .clipShape(Circle())
                        .background(
                            Circle()
                                .fill(Color.habitumCardBackground)
                        )
                    } else {
                        Circle()
                            .fill(Color.habitumCardBackground)
                            .frame(width: 38, height: 38)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.habitumTextSecondary)
                            )
                    }
                }
                .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
    }

    private var dateHeaderText: String {
        if habitsViewModel.isToday {
            return String(localized: "Hoy") + " · " + Date().headerFormatted
        } else {
            return habitsViewModel.selectedDate.headerFormatted
        }
    }

    // MARK: - Summary Section
    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 4) {


            HStack(spacing: 4) {
                // Habits count
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle")
                        .font(.caption)
                    Text(habitCountText)
                }

                if habitsViewModel.completedCount > 0 {
                    Text("·")
                    Text(completedCountText)
                        .foregroundColor(.habitumSuccess)
                }

                if habitsViewModel.pendingCount > 0 && habitsViewModel.isToday {
                    Text("·")
                    Text(pendingCountText)
                }
            }
            .font(.subheadline)
            .foregroundColor(.habitumTextPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
    }

    private var habitCountText: String {
        let count = habitsViewModel.totalCount
        if count == 1 {
            return "\(count) hábito"
        } else {
            return "\(count) hábitos"
        }
    }

    private var completedCountText: String {
        let count = habitsViewModel.completedCount
        if count == 1 {
            return "\(count) completado"
        } else {
            return "\(count) completados"
        }
    }

    private var pendingCountText: String {
        let count = habitsViewModel.pendingCount
        if count == 1 {
            return "\(count) pendiente"
        } else {
            return "\(count) pendientes"
        }
    }

    // MARK: - Habits Section
    private var habitsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Habits list
            if habitsViewModel.habitsForSelectedDate.isEmpty {
                emptyStateView
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(habitsViewModel.habitsForSelectedDate) { habitWithCompletion in
                        HabitCardView(habitWithCompletion: habitWithCompletion)
                            .padding(.horizontal, 20)
                    }
                }
            }
        }
    }

    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.badge.questionmark")
                .font(.system(size: 48))
                .foregroundColor(.habitumTextSecondary.opacity(0.5))

            VStack(spacing: 4) {
                Text(String(localized: "Sin hábitos para este día"))
                    .font(.headline)
                    .foregroundColor(.habitumTextPrimary)

                Text(String(localized: "Pulsa + para añadir un nuevo hábito"))
                    .font(.subheadline)
                    .foregroundColor(.habitumTextSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

// MARK: - Preview
#Preview {
    HomeView()
        .environmentObject(AuthViewModel())
        .environmentObject(HabitsViewModel.preview)
}
