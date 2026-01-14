//
//  HabitumApp.swift
//  Habitum
//
//  Main entry point for the Habitum app
//

import SwiftUI

@main
struct HabitumApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var habitsViewModel = HabitsViewModel()

    @AppStorage("colorScheme") private var colorScheme = 0 // 0: System, 1: Light, 2: Dark

    private var preferredColorScheme: ColorScheme? {
        switch colorScheme {
        case 1: return .light
        case 2: return .dark
        default: return nil // System
        }
    }

    init() {
        // Configure appearance
        configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(habitsViewModel)
                .preferredColorScheme(preferredColorScheme)
        }
    }

    private func configureAppearance() {
        // Use automatic backgrounds to respect dark/light mode
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance

        // Tab bar
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithTransparentBackground()

        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }
}
