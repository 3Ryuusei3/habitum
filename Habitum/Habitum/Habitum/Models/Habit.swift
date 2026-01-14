//
//  Habit.swift
//  Habitum
//
//  Habit model with flexible scheduling
//

import Foundation
import SwiftUI

// MARK: - Frequency Type
enum FrequencyType: String, Codable, CaseIterable {
    case daily = "daily"
    case specificDays = "specific_days"
    case timesPerDay = "times_per_day"
    case timesPerWeek = "times_per_week"

    var localizedName: String {
        switch self {
        case .daily:
            return String(localized: "Daily", comment: "Frequency type")
        case .specificDays:
            return String(localized: "Specific Days", comment: "Frequency type")
        case .timesPerDay:
            return String(localized: "Times per Day", comment: "Frequency type")
        case .timesPerWeek:
            return String(localized: "Times per Week", comment: "Frequency type")
        }
    }
}

// MARK: - Day of Week
enum DayOfWeek: String, Codable, CaseIterable, Identifiable {
    case mon, tue, wed, thu, fri, sat, sun

    var id: String { rawValue }

    var shortName: String {
        switch self {
        case .mon: return String(localized: "Mon", comment: "Monday short")
        case .tue: return String(localized: "Tue", comment: "Tuesday short")
        case .wed: return String(localized: "Wed", comment: "Wednesday short")
        case .thu: return String(localized: "Thu", comment: "Thursday short")
        case .fri: return String(localized: "Fri", comment: "Friday short")
        case .sat: return String(localized: "Sat", comment: "Saturday short")
        case .sun: return String(localized: "Sun", comment: "Sunday short")
        }
    }

    var fullName: String {
        switch self {
        case .mon: return String(localized: "Monday", comment: "Monday full")
        case .tue: return String(localized: "Tuesday", comment: "Tuesday full")
        case .wed: return String(localized: "Wednesday", comment: "Wednesday full")
        case .thu: return String(localized: "Thursday", comment: "Thursday full")
        case .fri: return String(localized: "Friday", comment: "Friday full")
        case .sat: return String(localized: "Saturday", comment: "Saturday full")
        case .sun: return String(localized: "Sunday", comment: "Sunday full")
        }
    }

    static func from(date: Date) -> DayOfWeek {
        let weekday = Calendar.current.component(.weekday, from: date)
        // Calendar weekday: 1 = Sunday, 2 = Monday, ..., 7 = Saturday
        switch weekday {
        case 1: return .sun
        case 2: return .mon
        case 3: return .tue
        case 4: return .wed
        case 5: return .thu
        case 6: return .fri
        case 7: return .sat
        default: return .mon
        }
    }
}

// MARK: - Time of Day
enum TimeOfDay: String, Codable, CaseIterable {
    case anytime = "anytime"
    case morning = "morning"
    case afternoon = "afternoon"
    case evening = "evening"

    var localizedName: String {
        switch self {
        case .anytime:
            return String(localized: "Anytime", comment: "Time of day")
        case .morning:
            return String(localized: "Morning", comment: "Time of day")
        case .afternoon:
            return String(localized: "Afternoon", comment: "Time of day")
        case .evening:
            return String(localized: "Evening", comment: "Time of day")
        }
    }

    var icon: String {
        switch self {
        case .anytime: return "clock"
        case .morning: return "sunrise.fill"
        case .afternoon: return "sun.max.fill"
        case .evening: return "moon.fill"
        }
    }
}

// MARK: - Target Unit
enum TargetUnit: String, Codable, CaseIterable {
    case times = "times"
    case minutes = "minutes"
    case hours = "hours"
    case glasses = "glasses"
    case pages = "pages"
    case kilometers = "kilometers"
    case steps = "steps"
    case custom = "custom"

    var localizedName: String {
        switch self {
        case .times:
            return String(localized: "times", comment: "Unit")
        case .minutes:
            return String(localized: "minutes", comment: "Unit")
        case .hours:
            return String(localized: "hours", comment: "Unit")
        case .glasses:
            return String(localized: "glasses", comment: "Unit")
        case .pages:
            return String(localized: "pages", comment: "Unit")
        case .kilometers:
            return String(localized: "km", comment: "Unit")
        case .steps:
            return String(localized: "steps", comment: "Unit")
        case .custom:
            return String(localized: "units", comment: "Unit")
        }
    }
}

// MARK: - Habit Model
struct Habit: Codable, Identifiable, Equatable {
    let id: UUID
    let userId: UUID
    var name: String
    var icon: String
    var color: String

    // Frequency
    var frequencyType: FrequencyType
    var frequencyDays: [String]
    var frequencyTimes: Int

    // Time
    var timeOfDay: TimeOfDay
    var scheduledTime: String? // HH:mm format

    // Target
    var targetValue: Int
    var targetUnit: TargetUnit

    // Start date
    var startDate: Date
    // End date (optional, nil = no end)
    var endDate: Date?

    // Metadata
    var isArchived: Bool
    var sortOrder: Int
    let createdAt: Date?
    var updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case icon
        case color
        case frequencyType = "frequency_type"
        case frequencyDays = "frequency_days"
        case frequencyTimes = "frequency_times"
        case timeOfDay = "time_of_day"
        case scheduledTime = "scheduled_time"
        case targetValue = "target_value"
        case targetUnit = "target_unit"
        case startDate = "start_date"
        case endDate = "end_date"
        case isArchived = "is_archived"
        case sortOrder = "sort_order"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // MARK: - Custom Decoding
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        userId = try container.decode(UUID.self, forKey: .userId)
        name = try container.decode(String.self, forKey: .name)
        icon = try container.decode(String.self, forKey: .icon)
        color = try container.decode(String.self, forKey: .color)
        frequencyType = try container.decode(FrequencyType.self, forKey: .frequencyType)
        frequencyDays = try container.decode([String].self, forKey: .frequencyDays)
        frequencyTimes = try container.decode(Int.self, forKey: .frequencyTimes)
        timeOfDay = try container.decode(TimeOfDay.self, forKey: .timeOfDay)
        scheduledTime = try container.decodeIfPresent(String.self, forKey: .scheduledTime)
        targetValue = try container.decode(Int.self, forKey: .targetValue)
        targetUnit = try container.decode(TargetUnit.self, forKey: .targetUnit)
        
        // Decode start_date as string from Supabase DATE type
        if let startDateString = try? container.decode(String.self, forKey: .startDate),
           let decodedDate = Date.fromDateOnlyString(startDateString) {
            startDate = decodedDate
        } else {
            // Default to today if not present or invalid
            startDate = Calendar.current.startOfDay(for: Date())
        }
        
        // Decode end_date as string from Supabase DATE type (optional)
        if let endDateString = try? container.decodeIfPresent(String.self, forKey: .endDate),
           let decodedEndDate = Date.fromDateOnlyString(endDateString) {
            endDate = decodedEndDate
        } else {
            endDate = nil
        }
        
        isArchived = try container.decode(Bool.self, forKey: .isArchived)
        sortOrder = try container.decode(Int.self, forKey: .sortOrder)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
    }
    
    // MARK: - Custom Encoding
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(userId, forKey: .userId)
        try container.encode(name, forKey: .name)
        try container.encode(icon, forKey: .icon)
        try container.encode(color, forKey: .color)
        try container.encode(frequencyType, forKey: .frequencyType)
        try container.encode(frequencyDays, forKey: .frequencyDays)
        try container.encode(frequencyTimes, forKey: .frequencyTimes)
        try container.encode(timeOfDay, forKey: .timeOfDay)
        try container.encodeIfPresent(scheduledTime, forKey: .scheduledTime)
        try container.encode(targetValue, forKey: .targetValue)
        try container.encode(targetUnit, forKey: .targetUnit)
        
        // Encode start_date as string for Supabase DATE type
        try container.encode(startDate.toDateOnlyString(), forKey: .startDate)
        
        // Encode end_date as string for Supabase DATE type (optional)
        if let endDate = endDate {
            try container.encode(endDate.toDateOnlyString(), forKey: .endDate)
        } else {
            try container.encodeNil(forKey: .endDate)
        }
        
        try container.encode(isArchived, forKey: .isArchived)
        try container.encode(sortOrder, forKey: .sortOrder)
        try container.encodeIfPresent(createdAt, forKey: .createdAt)
        try container.encodeIfPresent(updatedAt, forKey: .updatedAt)
    }

    // MARK: - Computed Properties

    var swiftUIColor: Color {
        Color(hex: color) ?? .blue
    }

    var frequencyDaysSet: Set<DayOfWeek> {
        Set(frequencyDays.compactMap { DayOfWeek(rawValue: $0) })
    }

    var formattedTarget: String {
        "\(targetValue) \(targetUnit.localizedName)"
    }

    var formattedScheduledTime: String? {
        guard let time = scheduledTime else { return nil }
        return time
    }

    // MARK: - Methods

    func shouldShowOn(date: Date) -> Bool {
        let calendar = Calendar.current
        let dateStart = calendar.startOfDay(for: date)
        let habitStart = calendar.startOfDay(for: startDate)
        
        // Don't show if date is before start date
        guard dateStart >= habitStart else { return false }
        
        // Don't show if date is after end date (if set)
        if let endDate = endDate {
            let habitEnd = calendar.startOfDay(for: endDate)
            guard dateStart <= habitEnd else { return false }
        }
        
        switch frequencyType {
        case .daily:
            return true
        case .specificDays:
            let dayOfWeek = DayOfWeek.from(date: date)
            return frequencyDays.contains(dayOfWeek.rawValue)
        case .timesPerDay:
            return true
        case .timesPerWeek:
            // Show every day, but track weekly completion
            return true
        }
    }

    // MARK: - Convenience Initializer

    init(
        id: UUID = UUID(),
        userId: UUID,
        name: String,
        icon: String = "star.fill",
        color: String = "#007AFF",
        frequencyType: FrequencyType = .daily,
        frequencyDays: [String] = [],
        frequencyTimes: Int = 1,
        timeOfDay: TimeOfDay = .anytime,
        scheduledTime: String? = nil,
        targetValue: Int = 1,
        targetUnit: TargetUnit = .times,
        startDate: Date = Calendar.current.startOfDay(for: Date()),
        endDate: Date? = nil,
        isArchived: Bool = false,
        sortOrder: Int = 0,
        createdAt: Date? = nil,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.icon = icon
        self.color = color
        self.frequencyType = frequencyType
        self.frequencyDays = frequencyDays
        self.frequencyTimes = frequencyTimes
        self.timeOfDay = timeOfDay
        self.scheduledTime = scheduledTime
        self.targetValue = targetValue
        self.targetUnit = targetUnit
        self.startDate = Calendar.current.startOfDay(for: startDate)
        self.endDate = endDate != nil ? Calendar.current.startOfDay(for: endDate!) : nil
        self.isArchived = isArchived
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - DTO for Creating/Updating
struct HabitDTO: Codable {
    var userId: UUID?
    var name: String
    var icon: String
    var color: String
    var frequencyType: String
    var frequencyDays: [String]
    var frequencyTimes: Int
    var timeOfDay: String
    var scheduledTime: String?
    var targetValue: Int
    var targetUnit: String
    var startDate: String
    var endDate: String?
    var isArchived: Bool?
    var sortOrder: Int?

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case name
        case icon
        case color
        case frequencyType = "frequency_type"
        case frequencyDays = "frequency_days"
        case frequencyTimes = "frequency_times"
        case timeOfDay = "time_of_day"
        case scheduledTime = "scheduled_time"
        case targetValue = "target_value"
        case targetUnit = "target_unit"
        case startDate = "start_date"
        case endDate = "end_date"
        case isArchived = "is_archived"
        case sortOrder = "sort_order"
    }

    init(from habit: Habit) {
        self.userId = habit.userId // Always set userId
        self.name = habit.name
        self.icon = habit.icon
        self.color = habit.color
        self.frequencyType = habit.frequencyType.rawValue
        self.frequencyDays = habit.frequencyDays
        self.frequencyTimes = habit.frequencyTimes
        self.timeOfDay = habit.timeOfDay.rawValue
        self.scheduledTime = habit.scheduledTime
        self.targetValue = habit.targetValue
        self.targetUnit = habit.targetUnit.rawValue
        self.startDate = habit.startDate.toDateOnlyString()
        self.endDate = habit.endDate?.toDateOnlyString()
        self.isArchived = habit.isArchived
        self.sortOrder = habit.sortOrder
    }
}

// MARK: - Preview Data
extension Habit {
    static let previewRead = Habit(
        id: UUID(),
        userId: UUID(),
        name: "Read",
        icon: "book.fill",
        color: "#5B7FFF",
        frequencyType: .daily,
        frequencyDays: [],
        frequencyTimes: 1,
        timeOfDay: .anytime,
        scheduledTime: nil,
        targetValue: 25,
        targetUnit: .minutes,
        isArchived: false,
        sortOrder: 0,
        createdAt: Date(),
        updatedAt: Date()
    )

    static let previewDrinkWater = Habit(
        id: UUID(),
        userId: UUID(),
        name: "Drink water",
        icon: "drop.fill",
        color: "#4FC3F7",
        frequencyType: .timesPerDay,
        frequencyDays: [],
        frequencyTimes: 8,
        timeOfDay: .morning,
        scheduledTime: "09:00",
        targetValue: 8,
        targetUnit: .glasses,
        isArchived: false,
        sortOrder: 1,
        createdAt: Date(),
        updatedAt: Date()
    )

    static let previewPushups = Habit(
        id: UUID(),
        userId: UUID(),
        name: "Push-ups",
        icon: "figure.strengthtraining.traditional",
        color: "#FFB74D",
        frequencyType: .daily,
        frequencyDays: [],
        frequencyTimes: 1,
        timeOfDay: .evening,
        scheduledTime: "18:00",
        targetValue: 20,
        targetUnit: .times,
        isArchived: false,
        sortOrder: 2,
        createdAt: Date(),
        updatedAt: Date()
    )

    static let previewList = [previewRead, previewDrinkWater, previewPushups]
}
