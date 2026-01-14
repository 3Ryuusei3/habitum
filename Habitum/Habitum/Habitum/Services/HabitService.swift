//
//  HabitService.swift
//  Habitum
//
//  Service for managing habits and completions with Supabase
//

import Foundation
import Combine
import Supabase

enum HabitError: LocalizedError {
    case fetchFailed(String)
    case createFailed(String)
    case updateFailed(String)
    case deleteFailed(String)
    case notAuthenticated
    case habitNotFound

    var errorDescription: String? {
        switch self {
        case .fetchFailed(let message):
            return String(localized: "Failed to fetch habits: \(message)")
        case .createFailed(let message):
            return String(localized: "Failed to create habit: \(message)")
        case .updateFailed(let message):
            return String(localized: "Failed to update habit: \(message)")
        case .deleteFailed(let message):
            return String(localized: "Failed to delete habit: \(message)")
        case .notAuthenticated:
            return String(localized: "Please sign in to continue")
        case .habitNotFound:
            return String(localized: "Habit not found")
        }
    }
}

@MainActor
final class HabitService: ObservableObject {
    static let shared = HabitService()

    private let client = SupabaseConfig.client

    private init() {}

    // MARK: - Fetch Habits

    func fetchHabits(for userId: UUID) async throws -> [Habit] {
        do {
            let habits: [Habit] = try await client
                .from(SupabaseTable.habits)
                .select()
                .eq("user_id", value: userId)
                .eq("is_archived", value: false)
                .order("sort_order", ascending: true)
                .order("created_at", ascending: true)
                .execute()
                .value

            return habits
        } catch {
            throw HabitError.fetchFailed(error.localizedDescription)
        }
    }

    func fetchHabit(id: UUID) async throws -> Habit {
        do {
            let habit: Habit = try await client
                .from(SupabaseTable.habits)
                .select()
                .eq("id", value: id)
                .single()
                .execute()
                .value

            return habit
        } catch {
            throw HabitError.habitNotFound
        }
    }

    // MARK: - Create Habit

    func createHabit(_ habit: Habit) async throws -> Habit {
        do {
            let dto = HabitDTO(from: habit)

            print("Creating habit with DTO: \(dto)")
            print("User ID: \(dto.userId?.uuidString ?? "nil")")

            let created: Habit = try await client
                .from(SupabaseTable.habits)
                .insert(dto)
                .select()
                .single()
                .execute()
                .value

            print("Successfully created habit: \(created.id)")
            return created
        } catch {
            print("Error creating habit: \(error)")
            print("Error localized description: \(error.localizedDescription)")
            throw HabitError.createFailed(error.localizedDescription)
        }
    }

    // MARK: - Update Habit

    func updateHabit(_ habit: Habit) async throws -> Habit {
        do {
            let dto = HabitDTO(from: habit)

            let updated: Habit = try await client
                .from(SupabaseTable.habits)
                .update(dto)
                .eq("id", value: habit.id)
                .select()
                .single()
                .execute()
                .value

            return updated
        } catch {
            throw HabitError.updateFailed(error.localizedDescription)
        }
    }

    // MARK: - Delete Habit

    func deleteHabit(id: UUID) async throws {
        do {
            try await client
                .from(SupabaseTable.habits)
                .delete()
                .eq("id", value: id)
                .execute()
        } catch {
            throw HabitError.deleteFailed(error.localizedDescription)
        }
    }

    // MARK: - Archive Habit

    func archiveHabit(id: UUID) async throws {
        do {
            try await client
                .from(SupabaseTable.habits)
                .update(["is_archived": true])
                .eq("id", value: id)
                .execute()
        } catch {
            throw HabitError.updateFailed(error.localizedDescription)
        }
    }

    // MARK: - Completions

    func fetchCompletions(for userId: UUID, date: Date) async throws -> [HabitCompletion] {
        let dateString = date.toDateOnlyString()

        do {
            let completions: [HabitCompletion] = try await client
                .from(SupabaseTable.habitCompletions)
                .select()
                .eq("user_id", value: userId)
                .eq("date", value: dateString)
                .execute()
                .value

            return completions
        } catch {
            throw HabitError.fetchFailed(error.localizedDescription)
        }
    }

    func fetchCompletions(for habitId: UUID, from startDate: Date, to endDate: Date) async throws -> [HabitCompletion] {
        let startString = startDate.toDateOnlyString()
        let endString = endDate.toDateOnlyString()

        do {
            let completions: [HabitCompletion] = try await client
                .from(SupabaseTable.habitCompletions)
                .select()
                .eq("habit_id", value: habitId)
                .gte("date", value: startString)
                .lte("date", value: endString)
                .execute()
                .value

            return completions
        } catch {
            throw HabitError.fetchFailed(error.localizedDescription)
        }
    }

    // MARK: - Toggle/Update Completion

    func toggleCompletion(
        habitId: UUID,
        userId: UUID,
        date: Date,
        targetValue: Int
    ) async throws -> HabitCompletion {
        let dateString = date.toDateOnlyString()

        // Check if completion exists
        do {
            let existing: [HabitCompletion] = try await client
                .from(SupabaseTable.habitCompletions)
                .select()
                .eq("habit_id", value: habitId)
                .eq("date", value: dateString)
                .eq("completion_number", value: 1)
                .execute()
                .value

            if let completion = existing.first {
                // Toggle existing completion
                let newIsCompleted = !completion.isCompleted
                let newValue = newIsCompleted ? targetValue : 0

                struct UpdateData: Codable {
                    let isCompleted: Bool
                    let completedValue: Int
                    let completedAt: String?

                    enum CodingKeys: String, CodingKey {
                        case isCompleted = "is_completed"
                        case completedValue = "completed_value"
                        case completedAt = "completed_at"
                    }
                }

                let updateData = UpdateData(
                    isCompleted: newIsCompleted,
                    completedValue: newValue,
                    completedAt: newIsCompleted ? Date().ISO8601Format() : nil
                )

                let updated: HabitCompletion = try await client
                    .from(SupabaseTable.habitCompletions)
                    .update(updateData)
                    .eq("id", value: completion.id)
                    .select()
                    .single()
                    .execute()
                    .value

                return updated
            } else {
                // Create new completion
                let dto = HabitCompletionDTO(
                    habitId: habitId,
                    userId: userId,
                    date: date,
                    completedValue: targetValue,
                    isCompleted: true,
                    completionNumber: 1,
                    completedAt: Date()
                )

                let created: HabitCompletion = try await client
                    .from(SupabaseTable.habitCompletions)
                    .insert(dto)
                    .select()
                    .single()
                    .execute()
                    .value

                return created
            }
        } catch {
            throw HabitError.updateFailed(error.localizedDescription)
        }
    }

    func updateCompletionProgress(
        habitId: UUID,
        userId: UUID,
        date: Date,
        value: Int,
        targetValue: Int
    ) async throws -> HabitCompletion {
        let dateString = date.toDateOnlyString()

        do {
            let existing: [HabitCompletion] = try await client
                .from(SupabaseTable.habitCompletions)
                .select()
                .eq("habit_id", value: habitId)
                .eq("date", value: dateString)
                .eq("completion_number", value: 1)
                .execute()
                .value

            let isCompleted = value >= targetValue

            if let completion = existing.first {
                struct UpdateData: Codable {
                    let completedValue: Int
                    let isCompleted: Bool
                    let completedAt: String?

                    enum CodingKeys: String, CodingKey {
                        case completedValue = "completed_value"
                        case isCompleted = "is_completed"
                        case completedAt = "completed_at"
                    }
                }

                let updateData = UpdateData(
                    completedValue: value,
                    isCompleted: isCompleted,
                    completedAt: isCompleted ? Date().ISO8601Format() : nil
                )

                let updated: HabitCompletion = try await client
                    .from(SupabaseTable.habitCompletions)
                    .update(updateData)
                    .eq("id", value: completion.id)
                    .select()
                    .single()
                    .execute()
                    .value

                return updated
            } else {
                let dto = HabitCompletionDTO(
                    habitId: habitId,
                    userId: userId,
                    date: date,
                    completedValue: value,
                    isCompleted: isCompleted,
                    completionNumber: 1,
                    completedAt: isCompleted ? Date() : nil
                )

                let created: HabitCompletion = try await client
                    .from(SupabaseTable.habitCompletions)
                    .insert(dto)
                    .select()
                    .single()
                    .execute()
                    .value

                return created
            }
        } catch {
            throw HabitError.updateFailed(error.localizedDescription)
        }
    }
}
