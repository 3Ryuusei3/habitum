//
//  MainTabView.swift
//  Habitum
//
//  Main tab bar view with Today and Completion tabs
//

import SwiftUI

enum MainTab: Int, CaseIterable {
    case today
    case completion

    var title: String {
        switch self {
        case .today:
            return String(localized: "Hoy")
        case .completion:
            return String(localized: "Listado")
        }
    }

    var icon: String {
        switch self {
        case .today:
            return "list.bullet"
        case .completion:
            return "checkmark.circle"
        }
    }

    var selectedIcon: String {
        switch self {
        case .today:
            return "list.bullet"
        case .completion:
            return "checkmark.circle.fill"
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var selectedTab: MainTab = .today
    @State private var showAddHabit = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(MainTab.today)

                CompletionListView()
                    .tag(MainTab.completion)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .onChange(of: selectedTab) { oldValue, newValue in
                // When switching back to Today tab, refresh data to get latest changes
                if newValue == .today && oldValue == .completion {
                    Task {
                        await habitsViewModel.loadData()
                    }
                }
            }

            // Custom tab bar with add button in same row
            customTabBarWithAddButton
        }
        .ignoresSafeArea(.keyboard)
        .sheet(isPresented: $showAddHabit) {
            AddHabitView()
        }
        .task {
            await habitsViewModel.loadData()
        }
    }

    // MARK: - Custom Tab Bar with Add Button
    private var customTabBarWithAddButton: some View {
        HStack(spacing: 12) {
            // Tab buttons on the left
            HStack(spacing: 0) {
                ForEach(MainTab.allCases, id: \.rawValue) { tab in
                    tabButton(for: tab)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
            )

            Spacer()

            // Add button on the right
            Button {
                showAddHabit = true
            } label: {
                Image(systemName: "plus")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(
                        Circle()
                            .fill(Color.habitumPrimary)
                            .shadow(color: .habitumPrimary.opacity(0.4), radius: 12, x: 0, y: 6)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }

    // MARK: - Custom Tab Bar (deprecated, kept for reference)
    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases, id: \.rawValue) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
        )
        .padding(.horizontal, 60)
        .padding(.bottom, 20)
    }

    private func tabButton(for tab: MainTab) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: selectedTab == tab ? tab.selectedIcon : tab.icon)
                    .font(.system(size: 18, weight: .medium))

                if selectedTab == tab {
                    Text(tab.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
            }
            .foregroundColor(selectedTab == tab ? (Color(UIColor.label)) : .habitumTextSecondary)
            .padding(.horizontal, selectedTab == tab ? 16 : 12)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(selectedTab == tab ? Color.habitumPrimary.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }

}


// MARK: - Preview
#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
        .environmentObject(HabitsViewModel.preview)
}
