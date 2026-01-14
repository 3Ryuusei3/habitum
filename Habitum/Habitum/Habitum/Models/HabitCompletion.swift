//
//  HabitCompletion.swift
//  Habitum
//
//  Model for tracking habit completions
//

import Foundation

struct HabitCompletion: Codable, Identifiable, Equatable {
    let id: UUID
    let habitId: UUID
    let userId: UUID
    let date: Date
    var completedValue: Int
    var isCompleted: Bool
    var completionNumber: Int
    var completedAt: Date?
    var notes: String?
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case habitId = "habit_id"
        case userId = "user_id"
        case date
        case completedValue = "completed_value"
        case isCompleted = "is_completed"
        case completionNumber = "completion_number"
        case completedAt = "completed_at"
        case notes
        case createdAt = "created_at"
    }

    // MARK: - Custom Decoding
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        habitId = try container.decode(UUID.self, forKey: .habitId)
        userId = try container.decode(UUID.self, forKey: .userId)
        
        // Decode date as string from Supabase DATE type
        let dateString = try container.decode(String.self, forKey: .date)
        guard let decodedDate = Date.fromDateOnlyString(dateString) else {
            throw DecodingError.dataCorruptedError(forKey: .date, in: container, debugDescription: "Invalid date format: \(dateString)")
        }
        date = decodedDate
        
        completedValue = try container.decode(Int.self, forKey: .completedValue)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        completionNumber = try container.decode(Int.self, forKey: .completionNumber)
        completedAt = try container.decodeIfPresent(Date.self, forKey: .completedAt)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
    }
    
    // MARK: - Custom Encoding
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(habitId, forKey: .habitId)
        try container.encode(userId, forKey: .userId)
        
        // Encode date as string for Supabase DATE type
        try container.encode(date.toDateOnlyString(), forKey: .date)
        
        try container.encode(completedValue, forKey: .completedValue)
        try container.encode(isCompleted, forKey: .isCompleted)
        try container.encode(completionNumber, forKey: .completionNumber)
        try container.encodeIfPresent(completedAt, forKey: .completedAt)
        try container.encodeIfPresent(notes, forKey: .notes)
        try container.encodeIfPresent(createdAt, forKey: .createdAt)
    }

    // MARK: - Convenience Initializer
    init(
        id: UUID = UUID(),
        habitId: UUID,
        userId: UUID,
        date: Date,
        completedValue: Int = 0,
        isCompleted: Bool = false,
        completionNumber: Int = 1,
        completedAt: Date? = nil,
        notes: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.habitId = habitId
        self.userId = userId
        self.date = date
        self.completedValue = completedValue
        self.isCompleted = isCompleted
        self.completionNumber = completionNumber
        self.completedAt = completedAt
        self.notes = notes
        self.createdAt = createdAt
    }
}

// MARK: - DTO for Creating/Updating
struct HabitCompletionDTO: Codable {
    var habitId: UUID
    var userId: UUID
    var date: Date
    var completedValue: Int
    var isCompleted: Bool
    var completionNumber: Int
    var completedAt: Date?
    var notes: String?

    enum CodingKeys: String, CodingKey {
        case habitId = "habit_id"
        case userId = "user_id"
        case date
        case completedValue = "completed_value"
        case isCompleted = "is_completed"
        case completionNumber = "completion_number"
        case completedAt = "completed_at"
        case notes
    }

    init(from completion: HabitCompletion) {
        self.habitId = completion.habitId
        self.userId = completion.userId
        self.date = completion.date
        self.completedValue = completion.completedValue
        self.isCompleted = completion.isCompleted
        self.completionNumber = completion.completionNumber
        self.completedAt = completion.completedAt
        self.notes = completion.notes
    }

    init(
        habitId: UUID,
        userId: UUID,
        date: Date,
        completedValue: Int = 0,
        isCompleted: Bool = false,
        completionNumber: Int = 1,
        completedAt: Date? = nil,
        notes: String? = nil
    ) {
        self.habitId = habitId
        self.userId = userId
        self.date = date
        self.completedValue = completedValue
        self.isCompleted = isCompleted
        self.completionNumber = completionNumber
        self.completedAt = completedAt
        self.notes = notes
    }
    
    // MARK: - Custom Encoding
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(habitId, forKey: .habitId)
        try container.encode(userId, forKey: .userId)
        
        // Encode date as string for Supabase DATE type
        try container.encode(date.toDateOnlyString(), forKey: .date)
        
        try container.encode(completedValue, forKey: .completedValue)
        try container.encode(isCompleted, forKey: .isCompleted)
        try container.encode(completionNumber, forKey: .completionNumber)
        try container.encodeIfPresent(completedAt, forKey: .completedAt)
        try container.encodeIfPresent(notes, forKey: .notes)
    }
}

// MARK: - Habit with Completion Status
struct HabitWithCompletion: Identifiable, Equatable {
    let habit: Habit
    var completion: HabitCompletion?

    var id: UUID { habit.id }

    var isCompleted: Bool {
        completion?.isCompleted ?? false
    }

    var progress: Double {
        guard let completion = completion else { return 0 }
        guard habit.targetValue > 0 else { return completion.isCompleted ? 1.0 : 0 }
        return min(Double(completion.completedValue) / Double(habit.targetValue), 1.0)
    }

    var progressText: String {
        guard let completion = completion else {
            return "0/\(habit.targetValue)"
        }
        return "\(completion.completedValue)/\(habit.targetValue)"
    }

    var isMissed: Bool {
        guard let completion = completion else { return false }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let completionDate = calendar.startOfDay(for: completion.date)
        return completionDate < today && !completion.isCompleted
    }
}

// MARK: - Preview Data
extension HabitCompletion {
    static let preview = HabitCompletion(
        id: UUID(),
        habitId: Habit.previewRead.id,
        userId: UUID(),
        date: Date(),
        completedValue: 15,
        isCompleted: false,
        completionNumber: 1,
        completedAt: nil,
        notes: nil,
        createdAt: Date()
    )
}

extension HabitWithCompletion {
    static let previewRead = HabitWithCompletion(
        habit: .previewRead,
        completion: .preview
    )

    static let previewDrinkWater = HabitWithCompletion(
        habit: .previewDrinkWater,
        completion: HabitCompletion(
            habitId: Habit.previewDrinkWater.id,
            userId: UUID(),
            date: Date(),
            completedValue: 3,
            isCompleted: false,
            completionNumber: 1
        )
    )

    static let previewPushups = HabitWithCompletion(
        habit: .previewPushups,
        completion: nil
    )

    static let previewList = [previewRead, previewDrinkWater, previewPushups]
}
