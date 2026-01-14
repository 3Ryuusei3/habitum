//
//  CompletionListView.swift
//  Habitum
//
//  View showing habits with completion grid (like HabitKit)
//

import SwiftUI

struct CompletionListView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Header
                    headerSection

                    // Habits list with grids
                    if habitsViewModel.habits.isEmpty {
                        emptyStateView
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(habitsViewModel.habits) { habit in
                                HabitGridCardView(habit: habit)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }
                }
                .padding(.top, 20)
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
            VStack(alignment: .leading, spacing: 8) {
                Text(String(localized: "Listado"))
                    .font(.custom("Georgia", size: 32))
                    .fontWeight(.bold)
                    .foregroundColor(.habitumTextPrimary)

                Text(String(localized: "Historial de tus hábitos"))
                    .font(.subheadline)
                    .foregroundColor(.habitumTextSecondary)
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

    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.dots.scatter")
                .font(.system(size: 48))
                .foregroundColor(.habitumTextSecondary.opacity(0.5))

            VStack(spacing: 4) {
                Text(String(localized: "Sin hábitos"))
                    .font(.headline)
                    .foregroundColor(.habitumTextPrimary)

                Text(String(localized: "Crea un hábito para ver tu progreso"))
                    .font(.subheadline)
                    .foregroundColor(.habitumTextSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

// MARK: - Habit Grid Card View
struct HabitGridCardView: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    let habit: Habit

    @State private var completionHistory: [Date: Bool] = [:]
    @State private var completionProgress: [Date: Double] = [:] // date -> progress (0.0 to 1.0)
    @State private var isLoadingHistory = false

    private let calendar = Calendar.current

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header row
            headerRow

            // Grid of completion dots - full width, aligned to right
            HStack(alignment: .top, spacing: 0) {
                Spacer(minLength: 0)
                HabitGridView(
                    habit: habit,
                    completions: completionHistory,
                    completionProgress: completionProgress,
                    selectedDate: Date(), // Always today for this view
                    onDotTap: { date in
                        // Toggle completion for the tapped date
                        Task {
                            await toggleCompletionForDate(date)
                        }
                    }
                )
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.top, 4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.habitumCardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.habitumTextSecondary.opacity(0.1), lineWidth: 1)
        )
        .shadow(
            color: .black.opacity(0.06),
            radius: 8,
            x: 0,
            y: 4
        )
        .sheet(item: $habitsViewModel.habitToEdit) { habit in
            EditHabitView(habit: habit)
        }
        .task {
            await loadCompletionHistory()
        }
        .onChange(of: habitsViewModel.selectedDate) { _, _ in
            Task {
                await loadCompletionHistory()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("HabitCompletionChanged"))) { _ in
            Task {
                await loadCompletionHistory()
            }
        }
    }

    // MARK: - Header Row
    private var headerRow: some View {
        HStack(spacing: 12) {
            // Icon with habit color
            ZStack {
                Circle()
                    .fill(habit.swiftUIColor.opacity(0.15))
                    .frame(width: 36, height: 36)

                Image(systemName: habit.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(habit.swiftUIColor)
            }

            // Title and description
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.habitumTextPrimary)
                    .lineLimit(1)

                if habit.targetValue > 1 {
                    Text(habit.formattedTarget)
                        .font(.caption)
                        .foregroundColor(.habitumTextSecondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            // Edit and Delete buttons
            HStack(spacing: 12) {
                Button {
                    habitsViewModel.habitToEdit = habit
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.habitumTextSecondary)
                        .frame(width: 32, height: 32)
                        .background(Color.habitumTextSecondary.opacity(0.1))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Button {
                    Task {
                        await habitsViewModel.deleteHabit(habit)
                    }
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.habitumError)
                        .frame(width: 32, height: 32)
                        .background(Color.habitumError.opacity(0.1))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Load History
    private func loadCompletionHistory() async {
        isLoadingHistory = true

        let today = calendar.startOfDay(for: Date())
        let habitStart = calendar.startOfDay(for: habit.startDate)
        // Load from habit start date to today
        let startDate = max(habitStart, calendar.date(byAdding: .day, value: -84, to: today) ?? habitStart)

        do {
            let completions = try await HabitService.shared.fetchCompletions(
                for: habit.id,
                from: startDate,
                to: today
            )

            var history: [Date: Bool] = [:]
            var progress: [Date: Double] = [:]
            for completion in completions {
                let date = calendar.startOfDay(for: completion.date)
                history[date] = completion.isCompleted
                // Calculate progress (0.0 to 1.0)
                if habit.targetValue > 0 {
                    progress[date] = min(Double(completion.completedValue) / Double(habit.targetValue), 1.0)
                } else {
                    progress[date] = completion.isCompleted ? 1.0 : 0.0
                }
            }

            completionHistory = history
            completionProgress = progress
        } catch {
            print("Error loading completion history: \(error)")
        }

        isLoadingHistory = false
    }

    private func toggleCompletionForDate(_ date: Date) async {
        guard let userId = habitsViewModel.userId else { return }

        let dateToUse = calendar.startOfDay(for: date)
        let habitStart = calendar.startOfDay(for: habit.startDate)
        let todayStart = calendar.startOfDay(for: Date())

        // Don't allow marking dates before habit start date
        guard dateToUse >= habitStart else { return }

        // Don't allow marking dates after habit end date (if set)
        if let endDate = habit.endDate {
            let habitEnd = calendar.startOfDay(for: endDate)
            // If the habit ended yesterday or before, disable today and future dates
            if habitEnd < todayStart {
                return
            }
            // Can't mark dates after end date
            guard dateToUse <= habitEnd else { return }
        }

        // Can't mark future dates
        guard dateToUse <= todayStart else { return }

        // Temporarily set selectedDate to the tapped date to use ViewModel's incrementProgress
        let originalSelectedDate = habitsViewModel.selectedDate
        habitsViewModel.selectedDate = dateToUse

        // For habits with targetValue > 1, use incrementProgress
        if habit.targetValue > 1 {
            await habitsViewModel.incrementProgress(for: habit)
        } else {
            // For single-target habits, use toggle
            let wasCompleted = completionHistory[dateToUse] ?? false

            // Optimistic update
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                completionHistory[dateToUse] = !wasCompleted
                completionProgress[dateToUse] = !wasCompleted ? 1.0 : 0.0
            }

            // Server update
            do {
                _ = try await HabitService.shared.toggleCompletion(
                    habitId: habit.id,
                    userId: userId,
                    date: dateToUse,
                    targetValue: habit.targetValue
                )

                // Reload to get accurate data
                await loadCompletionHistory()

                // Update ViewModel cache for this date by reloading completions
                await habitsViewModel.loadCompletionsForDate(dateToUse)

                // Notify that a completion changed (for DaySelectorView to reload)
                NotificationCenter.default.post(name: NSNotification.Name("HabitCompletionChanged"), object: nil)

                // Haptic feedback
                let impactLight = UIImpactFeedbackGenerator(style: .light)
                impactLight.impactOccurred()
            } catch {
                print("Error toggling completion: \(error)")
                // Revert on error
                withAnimation {
                    completionHistory[dateToUse] = wasCompleted
                    completionProgress[dateToUse] = wasCompleted ? 1.0 : 0.0
                }
            }
        }

        // Restore original selected date
        habitsViewModel.selectedDate = originalSelectedDate

        // Reload completion history to reflect changes
        await loadCompletionHistory()
    }
}

// MARK: - Preview
#Preview {
    CompletionListView()
        .environmentObject(AuthViewModel())
        .environmentObject(HabitsViewModel.preview)
}
