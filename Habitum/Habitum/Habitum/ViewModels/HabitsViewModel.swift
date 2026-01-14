//
//  HabitsViewModel.swift
//  Habitum
//
//  ViewModel for managing habits and their completions
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class HabitsViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var habits: [Habit] = []
    @Published var completions: [UUID: HabitCompletion] = [:] // habitId -> completion (for selectedDate only)
    @Published var allCompletions: [Date: [UUID: HabitCompletion]] = [:] // date -> [habitId -> completion]
    @Published var habitsWithCompletions: [HabitWithCompletion] = []

    @Published var selectedDate: Date = Date()
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false

    // For adding/editing
    @Published var isShowingAddHabit = false
    @Published var habitToEdit: Habit?

    // MARK: - Private Properties
    private let habitService = HabitService.shared
    private let authService = AuthService.shared
    private let calendar = Calendar.current

    // MARK: - Computed Properties

    var userId: UUID? {
        authService.userId
    }

    var habitsForSelectedDate: [HabitWithCompletion] {
        habitsWithCompletions.filter { $0.habit.shouldShowOn(date: selectedDate) }
    }

    var groupedHabits: [(TimeOfDay, [HabitWithCompletion])] {
        let grouped = Dictionary(grouping: habitsForSelectedDate) { $0.habit.timeOfDay }
        let order: [TimeOfDay] = [.anytime, .morning, .afternoon, .evening]
        return order.compactMap { timeOfDay in
            guard let habits = grouped[timeOfDay], !habits.isEmpty else { return nil }
            return (timeOfDay, habits)
        }
    }

    var completedCount: Int {
        habitsForSelectedDate.filter { $0.isCompleted }.count
    }

    var totalCount: Int {
        habitsForSelectedDate.count
    }

    var pendingCount: Int {
        totalCount - completedCount
    }

    var completionPercentage: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    // MARK: - Date Selection

    func selectDate(_ date: Date) {
        selectedDate = date
        Task {
            // Check if we already have completions for this date
            let dateStart = calendar.startOfDay(for: date)
            
            if allCompletions[dateStart] != nil {
                // Use cached completions
                completions = allCompletions[dateStart] ?? [:]
                updateHabitsWithCompletions()
            } else {
                // Load from server
                await loadCompletions()
                updateHabitsWithCompletions()
            }
        }
    }

    func selectToday() {
        selectDate(Date())
    }

    // MARK: - Data Loading

    func loadData() async {
        guard let userId = userId else { return }

        isLoading = true
        errorMessage = nil

        do {
            habits = try await habitService.fetchHabits(for: userId)
            await loadCompletions()
            updateHabitsWithCompletions()
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    func loadCompletions() async {
        guard let userId = userId else { return }

        do {
            let dayCompletions = try await habitService.fetchCompletions(for: userId, date: selectedDate)
            let selectedDateStart = calendar.startOfDay(for: selectedDate)
            completions = Dictionary(uniqueKeysWithValues: dayCompletions.map { ($0.habitId, $0) })
            // Also store in allCompletions for calendar view
            allCompletions[selectedDateStart] = completions
        } catch {
            print("Error loading completions: \(error)")
        }
    }
    
    // Load completions for a specific date (for calendar view)
    func loadCompletionsForDate(_ date: Date) async {
        guard let userId = userId else { return }
        let dateStart = calendar.startOfDay(for: date)

        do {
            let dayCompletions = try await habitService.fetchCompletions(for: userId, date: date)
            let dateCompletionsDict = Dictionary(uniqueKeysWithValues: dayCompletions.map { ($0.habitId, $0) })
            allCompletions[dateStart] = dateCompletionsDict
        } catch {
            print("Error loading completions for date: \(error)")
        }
    }
    
    // Get completions for a specific date
    func getCompletions(for date: Date) -> [HabitWithCompletion] {
        let dateStart = calendar.startOfDay(for: date)
        
        guard let dateCompletions = allCompletions[dateStart] else {
            // Return habits without completions if not loaded
            return habits.map { HabitWithCompletion(habit: $0, completion: nil) }
        }
        
        return habits.map { habit in
            let completion = dateCompletions[habit.id]
            // Only use completion if it's for this specific date
            let isForDate = completion != nil && calendar.isDate(completion!.date, inSameDayAs: dateStart)
            return HabitWithCompletion(
                habit: habit,
                completion: isForDate ? completion : nil
            )
        }
    }

    private func updateHabitsWithCompletions() {
        let selectedDateStart = calendar.startOfDay(for: selectedDate)
        
        habitsWithCompletions = habits.map { habit in
            // Only use completion if it's for the selected date
            let completion = completions[habit.id]
            let isForSelectedDate = completion != nil && calendar.isDate(completion!.date, inSameDayAs: selectedDateStart)
            
            return HabitWithCompletion(
                habit: habit,
                completion: isForSelectedDate ? completion : nil
            )
        }
    }

    // MARK: - Habit CRUD

    func createHabit(_ habit: Habit) async {
        guard userId != nil else {
            print("ERROR: No userId available when creating habit")
            errorMessage = "No hay sesión activa. Por favor, vuelve a iniciar sesión."
            showError = true
            return
        }

        isLoading = true
        errorMessage = nil

        print("Creating habit: \(habit.name) for user: \(userId?.uuidString ?? "nil")")

        do {
            let created = try await habitService.createHabit(habit)
            habits.append(created)
            await loadCompletions() // Reload completions to ensure sync
            updateHabitsWithCompletions()
            isShowingAddHabit = false
            print("✅ Habit created successfully")
        } catch {
            print("❌ Error creating habit: \(error)")
            print("Error details: \(error.localizedDescription)")
            handleError(error)
            // Don't dismiss the sheet if there's an error
        }

        isLoading = false
    }

    func updateHabit(_ habit: Habit) async {
        isLoading = true

        do {
            let updated = try await habitService.updateHabit(habit)
            if let index = habits.firstIndex(where: { $0.id == habit.id }) {
                habits[index] = updated
                updateHabitsWithCompletions()
            }
            habitToEdit = nil
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    func deleteHabit(_ habit: Habit) async {
        isLoading = true

        do {
            try await habitService.deleteHabit(id: habit.id)
            habits.removeAll { $0.id == habit.id }
            completions.removeValue(forKey: habit.id)
            updateHabitsWithCompletions()
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    func archiveHabit(_ habit: Habit) async {
        isLoading = true

        do {
            try await habitService.archiveHabit(id: habit.id)
            habits.removeAll { $0.id == habit.id }
            updateHabitsWithCompletions()
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    // MARK: - Completions

    func toggleCompletion(for habit: Habit) async {
        guard let userId = userId else {
            print("Error: No userId available")
            return
        }

        // Use the start of the selected day to ensure consistency
        let dateToUse = calendar.startOfDay(for: selectedDate)
        let habitStart = calendar.startOfDay(for: habit.startDate)

        // Don't allow marking dates before habit start
        guard dateToUse >= habitStart else {
            print("Cannot mark dates before habit start")
            return
        }

        // For habits with targetValue > 1, use incremental progress
        if habit.targetValue > 1 {
            await incrementProgress(for: habit)
            return
        }

        // For habits with targetValue == 1, use toggle behavior
        // Optimistic update - only update completion for the selected date
        let wasCompleted = completions[habit.id]?.isCompleted ?? false
        // Check if the existing completion is for the same date
        let isSameDate = completions[habit.id]?.date == dateToUse

        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if let existing = completions[habit.id], isSameDate {
                // Update existing completion for this date
                var updated = existing
                updated.isCompleted = !wasCompleted
                updated.completedValue = wasCompleted ? 0 : habit.targetValue
                updated.completedAt = wasCompleted ? nil : Date()
                completions[habit.id] = updated
            } else {
                // Create new completion for this date
                completions[habit.id] = HabitCompletion(
                    habitId: habit.id,
                    userId: userId,
                    date: dateToUse,
                    completedValue: habit.targetValue,
                    isCompleted: true,
                    completionNumber: 1,
                    completedAt: Date()
                )
            }
            // Update allCompletions cache optimistically
            let dateStart = calendar.startOfDay(for: dateToUse)
            allCompletions[dateStart] = completions
            updateHabitsWithCompletions()
        }

        // Server update
        do {
            let completion = try await habitService.toggleCompletion(
                habitId: habit.id,
                userId: userId,
                date: dateToUse,
                targetValue: habit.targetValue
            )

            // Only update if the completion is for the selected date
            if calendar.isDate(completion.date, inSameDayAs: dateToUse) {
                withAnimation {
                    completions[habit.id] = completion
                    updateHabitsWithCompletions()
                }
            } else {
                // If completion is for a different date, reload completions for selected date
                await loadCompletions()
                updateHabitsWithCompletions()
            }
            
            // Update allCompletions cache for this date
            let dateStart = calendar.startOfDay(for: dateToUse)
            allCompletions[dateStart] = completions
            
            // Notify that a completion changed (for CompletionListView to reload)
            NotificationCenter.default.post(name: NSNotification.Name("HabitCompletionChanged"), object: nil)
        } catch {
            print("Error toggling completion: \(error)")
            // Revert on error
            withAnimation {
                if wasCompleted && isSameDate {
                    if var existing = completions[habit.id] {
                        existing.isCompleted = true
                        existing.completedValue = habit.targetValue
                        completions[habit.id] = existing
                    }
                } else {
                    completions.removeValue(forKey: habit.id)
                }
                updateHabitsWithCompletions()
            }
            handleError(error)
        }
    }

    func incrementProgress(for habit: Habit) async {
        guard let userId = userId else { return }

        let dateToUse = calendar.startOfDay(for: selectedDate)
        let currentValue = completions[habit.id]?.completedValue ?? 0
        let isCompleted = completions[habit.id]?.isCompleted ?? false
        
        // If already completed, reset to 0 (restart)
        // Otherwise, increment by 1
        let newValue: Int
        if isCompleted && currentValue >= habit.targetValue {
            // Reset to 0 when tapping after completion
            newValue = 0
        } else {
            // Increment by 1, but don't exceed targetValue
            newValue = min(currentValue + 1, habit.targetValue)
        }
        
        let willBeCompleted = newValue >= habit.targetValue

        // Optimistic update
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if var existing = completions[habit.id], calendar.isDate(existing.date, inSameDayAs: dateToUse) {
                existing.completedValue = newValue
                existing.isCompleted = willBeCompleted
                existing.completedAt = willBeCompleted ? Date() : nil
                completions[habit.id] = existing
            } else {
                completions[habit.id] = HabitCompletion(
                    habitId: habit.id,
                    userId: userId,
                    date: dateToUse,
                    completedValue: newValue,
                    isCompleted: willBeCompleted,
                    completionNumber: 1,
                    completedAt: willBeCompleted ? Date() : nil
                )
            }
            // Update allCompletions cache optimistically
            let dateStart = calendar.startOfDay(for: dateToUse)
            allCompletions[dateStart] = completions
            updateHabitsWithCompletions()
        }

        // Server update
        do {
            let completion = try await habitService.updateCompletionProgress(
                habitId: habit.id,
                userId: userId,
                date: dateToUse,
                value: newValue,
                targetValue: habit.targetValue
            )

            completions[habit.id] = completion
            let dateStart = calendar.startOfDay(for: dateToUse)
            allCompletions[dateStart] = completions
            updateHabitsWithCompletions()
            
            // Notify that a completion changed
            NotificationCenter.default.post(name: NSNotification.Name("HabitCompletionChanged"), object: nil)
        } catch {
            handleError(error)
        }
    }

    // MARK: - Helpers

    private func handleError(_ error: Error) {
        errorMessage = error.localizedDescription
        showError = true
    }

    func dismissError() {
        errorMessage = nil
        showError = false
    }
}

// MARK: - Preview Support
extension HabitsViewModel {
    static var preview: HabitsViewModel {
        let viewModel = HabitsViewModel()
        viewModel.habits = Habit.previewList
        viewModel.habitsWithCompletions = HabitWithCompletion.previewList
        return viewModel
    }
}
