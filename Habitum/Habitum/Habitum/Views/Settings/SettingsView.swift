//
//  SettingsView.swift
//  Habitum
//
//  App settings and profile management
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showEditName = false
    @State private var newName = ""
    @State private var showSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                // Profile section
                Section {
                    HStack(spacing: 16) {
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(Color.habitumAccent.opacity(0.15))
                                .frame(width: 60, height: 60)

                            Text(authViewModel.userName.prefix(1).uppercased())
                                .font(.title2.bold())
                                .foregroundColor(.habitumAccent)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(authViewModel.userName)
                                .font(.headline)

                            if let profile = authViewModel.currentProfile {
                                Text("Member since \(profile.createdAt?.formatted(date: .abbreviated, time: .omitted) ?? "")")
                                    .font(.caption)
                                    .foregroundColor(.habitumTextSecondary)
                            }
                        }

                        Spacer()

                        Button {
                            newName = authViewModel.userName
                            showEditName = true
                        } label: {
                            Image(systemName: "pencil.circle.fill")
                                .font(.title2)
                                .foregroundColor(.habitumAccent)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // Appearance section
                Section {
                    NavigationLink {
                        AppearanceSettingsView()
                    } label: {
                        Label("Appearance", systemImage: "paintbrush.fill")
                    }

                    NavigationLink {
                        NotificationSettingsView()
                    } label: {
                        Label("Notifications", systemImage: "bell.fill")
                    }

                    NavigationLink {
                        WeekStartSettingsView()
                    } label: {
                        Label("Week Start", systemImage: "calendar")
                    }
                } header: {
                    Text("Preferences")
                }

                // Data section
                Section {
                    NavigationLink {
                        ExportDataView()
                    } label: {
                        Label("Export Data", systemImage: "square.and.arrow.up")
                    }

                    NavigationLink {
                        ArchivedHabitsView()
                    } label: {
                        Label("Archived Habits", systemImage: "archivebox.fill")
                    }
                } header: {
                    Text("Data")
                }

                // About section
                Section {
                    Link(destination: URL(string: "https://habitum.app/privacy")!) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                    }

                    Link(destination: URL(string: "https://habitum.app/terms")!) {
                        Label("Terms of Service", systemImage: "doc.text.fill")
                    }

                    HStack {
                        Label("Version", systemImage: "info.circle.fill")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.habitumTextSecondary)
                    }
                } header: {
                    Text("About")
                }

                // Sign out section
                Section {
                    Button(role: .destructive) {
                        showSignOutConfirmation = true
                    } label: {
                        HStack {
                            Spacer()
                            Text("Sign Out")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "Settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Done")) {
                        dismiss()
                    }
                }
            }
            .alert(String(localized: "Edit Name"), isPresented: $showEditName) {
                TextField(String(localized: "Name"), text: $newName)
                Button(String(localized: "Cancel"), role: .cancel) {}
                Button(String(localized: "Save")) {
                    Task {
                        await authViewModel.updateName(newName)
                    }
                }
            }
            .confirmationDialog(
                String(localized: "Sign Out"),
                isPresented: $showSignOutConfirmation,
                titleVisibility: .visible
            ) {
                Button(String(localized: "Sign Out"), role: .destructive) {
                    Task {
                        await authViewModel.signOut()
                        dismiss()
                    }
                }
                Button(String(localized: "Cancel"), role: .cancel) {}
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

// MARK: - Placeholder Views
struct AppearanceSettingsView: View {
    @AppStorage("colorScheme") private var colorScheme = 0 // 0: System, 1: Light, 2: Dark

    var body: some View {
        List {
            Section {
                Picker("Theme", selection: $colorScheme) {
                    Text("System").tag(0)
                    Text("Light").tag(1)
                    Text("Dark").tag(2)
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Theme")
            } footer: {
                Text("Choose how Habitum looks on your device.")
            }
        }
        .navigationTitle(String(localized: "Appearance"))
    }
}

struct NotificationSettingsView: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("reminderTime") private var reminderTime = Date()

    var body: some View {
        List {
            Section {
                Toggle("Enable Notifications", isOn: $notificationsEnabled)
            }

            if notificationsEnabled {
                Section {
                    DatePicker(
                        "Daily Reminder",
                        selection: $reminderTime,
                        displayedComponents: .hourAndMinute
                    )
                } header: {
                    Text("Reminder Time")
                } footer: {
                    Text("Get a daily reminder to complete your habits.")
                }
            }
        }
        .navigationTitle(String(localized: "Notifications"))
    }
}

struct ExportDataView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "square.and.arrow.up.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.habitumAccent)

            Text("Export Your Data")
                .font(.title2.bold())

            Text("Download all your habits and completion history as a CSV file.")
                .multilineTextAlignment(.center)
                .foregroundColor(.habitumTextSecondary)

            Button {
                // TODO: Implement export
            } label: {
                Text("Export to CSV")
                    .primaryButtonStyle()
            }
            .padding(.horizontal, 40)

            Spacer()
        }
        .padding(.top, 60)
        .navigationTitle(String(localized: "Export Data"))
    }
}

struct WeekStartSettingsView: View {
    @AppStorage("firstWeekday") private var firstWeekday = 1 // 1 = Sunday, 2 = Monday, etc.

    private let weekdays: [(value: Int, name: String)] = [
        (1, "Sunday"),
        (2, "Monday"),
        (3, "Tuesday"),
        (4, "Wednesday"),
        (5, "Thursday"),
        (6, "Friday"),
        (7, "Saturday")
    ]

    var body: some View {
        List {
            Section {
                ForEach(weekdays, id: \.value) { weekday in
                    Button {
                        firstWeekday = weekday.value
                    } label: {
                        HStack {
                            Text(String(localized: String.LocalizationValue(weekday.name)))
                                .foregroundColor(.habitumTextPrimary)
                            Spacer()
                            if firstWeekday == weekday.value {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.habitumAccent)
                            }
                        }
                    }
                }
            } header: {
                Text("First Day of Week")
            } footer: {
                Text("Choose which day appears first in the habit grid view.")
            }
        }
        .navigationTitle(String(localized: "Week Start"))
    }
}

struct ArchivedHabitsView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "archivebox.fill")
                .font(.system(size: 60))
                .foregroundColor(.habitumTextSecondary)

            Text("No Archived Habits")
                .font(.title2.bold())

            Text("Habits you archive will appear here.")
                .foregroundColor(.habitumTextSecondary)

            Spacer()
        }
        .padding(.top, 60)
        .navigationTitle(String(localized: "Archived Habits"))
    }
}

// MARK: - Preview
#Preview {
    SettingsView()
        .environmentObject(AuthViewModel())
}
