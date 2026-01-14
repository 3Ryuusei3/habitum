//
//  HabitGridView.swift
//  Habitum
//
//  Grid view showing habit completion history as dots (HabitKit style)
//

import SwiftUI

struct HabitGridView: View {
    let habit: Habit
    let completions: [Date: Bool] // date -> isCompleted
    let completionProgress: [Date: Double]? // date -> progress (0.0 to 1.0), optional for backward compatibility
    let selectedDate: Date
    let onDotTap: (Date) -> Void

    @AppStorage("firstWeekday") private var firstWeekday = 1 // 1 = Sunday, 2 = Monday, etc.

    init(habit: Habit, completions: [Date: Bool], completionProgress: [Date: Double]? = nil, selectedDate: Date, onDotTap: @escaping (Date) -> Void) {
        self.habit = habit
        self.completions = completions
        self.completionProgress = completionProgress
        self.selectedDate = selectedDate
        self.onDotTap = onDotTap
    }

    private let calendar = Calendar.current
    private let dotSize: CGFloat = 10 // Fixed size, always 10
    private let dotSpacing: CGFloat = 2
    private let columnsCount: Int = 52 // Fixed number of columns (52 weeks)

    private var today: Date {
        calendar.startOfDay(for: Date())
    }

    private var habitStartDate: Date {
        calendar.startOfDay(for: habit.startDate)
    }

    // Convert row index (0-6) to actual weekday (1-7) based on firstWeekday preference
    // Calendar weekday: 1 = Sunday, 2 = Monday, ..., 7 = Saturday
    private func weekdayForRow(_ row: Int) -> Int {
        // firstWeekday is 1-7 (1=Sunday, 2=Monday, etc.)
        // row is 0-6
        // Return the actual weekday number (1-7) for this row
        let weekday = ((firstWeekday - 1) + row) % 7 + 1
        return weekday
    }

    // Convert actual weekday (1-7) to row index (0-6) based on firstWeekday preference
    private func rowForWeekday(_ weekday: Int) -> Int {
        // weekday is 1-7 (1=Sunday, 2=Monday, etc.)
        // firstWeekday is 1-7
        // Return the row index (0-6) for this weekday
        let row = (weekday - firstWeekday + 7) % 7
        return row
    }

    // Check if we can mark a date (can mark any date from habit start onwards, but not future dates)
    private func canMarkDate(_ date: Date) -> Bool {
        let dateStart = calendar.startOfDay(for: date)
        let habitStart = habitStartDate
        let todayStart = today

        // Can't mark dates before habit start or after today
        guard dateStart >= habitStart && dateStart <= todayStart else { return false }

        // Can't mark dates after habit end date (if set)
        if let endDate = habit.endDate {
            let habitEnd = calendar.startOfDay(for: endDate)
            // If the habit ended yesterday or before, disable today and future dates
            if habitEnd < todayStart {
                return false
            }
            // Can't mark dates after end date
            guard dateStart <= habitEnd else { return false }
        }

        return true
    }

    // Calculate the date for a specific position in the grid
    // Today is always in the rightmost column
    private func dateForPosition(row: Int, col: Int) -> Date {
        let todayStart = today
        let todayWeekday = calendar.component(.weekday, from: todayStart) // 1-7 (1=Sunday)
        let todayRow = rowForWeekday(todayWeekday) // Convert to row index based on firstWeekday

        // Calculate how many days from today this position is
        // Today is at the rightmost column (columnsCount - 1)
        let daysFromToday = (col - (columnsCount - 1)) * 7 + (row - todayRow)

        // Always return a valid date, even if it's before habit start or in the future
        if let targetDate = calendar.date(byAdding: .day, value: daysFromToday, to: todayStart) {
            return calendar.startOfDay(for: targetDate)
        }

        // Fallback (shouldn't happen, but return today if calculation fails)
        return todayStart
    }

    // Check if a date is in the future (should be transparent)
    private func isFutureDate(_ date: Date) -> Bool {
        let dateStart = calendar.startOfDay(for: date)
        let todayStart = today
        return dateStart > todayStart
    }

    // Check if a date is before habit start (should be dark and not clickable)
    private func isBeforeHabitStart(_ date: Date) -> Bool {
        let dateStart = calendar.startOfDay(for: date)
        let habitStart = habitStartDate
        return dateStart < habitStart
    }

    // Check if a date is after habit end (should be disabled)
    private func isAfterHabitEnd(_ date: Date) -> Bool {
        guard let endDate = habit.endDate else { return false }
        let dateStart = calendar.startOfDay(for: date)
        let habitEnd = calendar.startOfDay(for: endDate)
        let todayStart = today

        // If habit ended before today, disable today and future dates
        if habitEnd < todayStart {
            return dateStart >= todayStart
        }
        // Otherwise, disable dates after end date
        return dateStart > habitEnd
    }
    
    // Get the last valid date for this habit (end date if set, otherwise today)
    private var lastValidDate: Date {
        if let endDate = habit.endDate {
            let habitEnd = calendar.startOfDay(for: endDate)
            let todayStart = today
            // Return the earlier of end date or today
            return habitEnd < todayStart ? habitEnd : todayStart
        }
        return today
    }
    
    // Find the column and row for a specific date
    private func positionForDate(_ targetDate: Date) -> (row: Int, col: Int)? {
        let targetStart = calendar.startOfDay(for: targetDate)
        let todayStart = today
        let todayWeekday = calendar.component(.weekday, from: todayStart)
        let todayRow = rowForWeekday(todayWeekday)
        
        // Calculate days difference (positive = future, negative = past)
        let daysDiff = calendar.dateComponents([.day], from: todayStart, to: targetStart).day ?? 0
        
        // Calculate which column this date should be in
        // Today is at column (columnsCount - 1)
        let weeksDiff = daysDiff / 7
        let daysInWeek = daysDiff % 7
        let targetCol = columnsCount - 1 + weeksDiff
        let targetRow = (todayRow + daysInWeek + 7) % 7
        
        // Check if the calculated position is valid
        if targetCol >= 0 && targetCol < columnsCount {
            return (targetRow, targetCol)
        }
        
        return nil
    }
    
    // Helper function to scroll to appropriate position
    private func scrollToAppropriatePosition(proxy: ScrollViewProxy) {
        // If habit has ended, try to scroll to the last valid date
        if let endDate = habit.endDate {
            let habitEnd = calendar.startOfDay(for: endDate)
            let todayStart = today
            
            // If habit ended before today, scroll to end date
            if habitEnd < todayStart {
                if let position = positionForDate(habitEnd) {
                    let endDateWeekday = calendar.component(.weekday, from: habitEnd)
                    let endDateRow = rowForWeekday(endDateWeekday)
                    // Try to find a valid dot ID for this position
                    let dotId = "dot-\(endDateRow)-\(position.col)"
                    proxy.scrollTo(dotId, anchor: .trailing)
                    return
                }
                // If we can't find the position, scroll to the end
                proxy.scrollTo("grid-content", anchor: .trailing)
                return
            }
        }
        
        // Otherwise, scroll to today
        let todayWeekday = calendar.component(.weekday, from: today)
        let todayRow = rowForWeekday(todayWeekday)
        let todayCol = columnsCount - 1
        proxy.scrollTo("today-\(todayRow)-\(todayCol)", anchor: .trailing)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    Spacer(minLength: 0)

                    VStack(alignment: .leading, spacing: dotSpacing) {
                        ForEach(0..<7, id: \.self) { row in
                            HStack(spacing: dotSpacing) {
                                // Render all columns
                                ForEach(0..<columnsCount, id: \.self) { col in
                                    Group {
                                        let date = dateForPosition(row: row, col: col)
                                        let dateStart = calendar.startOfDay(for: date)
                                        let isToday = calendar.isDateInToday(date)
                                        let isFuture = isFutureDate(date)
                                        let isBeforeStart = isBeforeHabitStart(date)
                                        let isAfterEnd = isAfterHabitEnd(date)
                                        let canMark = canMarkDate(date)

                                        if isFuture {
                                            // Future dates: transparent
                                            RoundedRectangle(cornerRadius: 2)
                                                .fill(Color.clear)
                                                .frame(width: dotSize, height: dotSize)
                                                .id("future-\(row)-\(col)")
                                        } else if isBeforeStart {
                                            // Dates before habit start: dark and not clickable
                                            RoundedRectangle(cornerRadius: 2)
                                                .fill(Color.habitumTextSecondary.opacity(0.15))
                                                .frame(width: dotSize, height: dotSize)
                                                .id("before-start-\(row)-\(col)")
                                        } else if isAfterEnd {
                                            // Dates after habit end: disabled (dark and not clickable)
                                            RoundedRectangle(cornerRadius: 2)
                                                .fill(Color.habitumTextSecondary.opacity(0.15))
                                                .frame(width: dotSize, height: dotSize)
                                                .id("after-end-\(row)-\(col)")
                                        } else {
                                            // Valid dates: show dot
                                            let progress = completionProgress?[dateStart] ?? (completions[dateStart] ?? false ? 1.0 : 0.0)
                                            DotView(
                                                date: date,
                                                isCompleted: completions[dateStart] ?? false,
                                                progress: progress,
                                                isToday: isToday,
                                                isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                                                color: habit.swiftUIColor,
                                                size: dotSize,
                                                isDisabled: !canMark,
                                                hasMultipleTargets: habit.targetValue > 1
                                            )
                                            .id(isToday ? "today-\(row)-\(col)" : "dot-\(row)-\(col)")
                                            .contentShape(Rectangle())
                                            .onTapGesture {
                                                if canMark {
                                                    onDotTap(date)
                                                    let impactLight = UIImpactFeedbackGenerator(style: .light)
                                                    impactLight.impactOccurred()
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            .id("row-\(row)")
                        }
                    }
                    .id("grid-content")
                }
            }
            .onAppear {
                // Scroll to appropriate position
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        scrollToAppropriatePosition(proxy: proxy)
                    }
                }
            }
            .onChange(of: firstWeekday) { _, _ in
                // Re-scroll when firstWeekday changes
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        scrollToAppropriatePosition(proxy: proxy)
                    }
                }
            }
        }
        .frame(height: CGFloat(7) * (dotSize + dotSpacing))
    }
}

// MARK: - Dot View (Square style like HabitKit)
struct DotView: View {
    let date: Date
    let isCompleted: Bool
    let progress: Double // 0.0 to 1.0
    let isToday: Bool
    let isSelected: Bool
    let color: Color
    let size: CGFloat
    let isDisabled: Bool
    let hasMultipleTargets: Bool

    init(date: Date, isCompleted: Bool, progress: Double = 0.0, isToday: Bool, isSelected: Bool, color: Color, size: CGFloat, isDisabled: Bool = false, hasMultipleTargets: Bool = false) {
        self.date = date
        self.isCompleted = isCompleted
        self.progress = progress
        self.isToday = isToday
        self.isSelected = isSelected
        self.color = color
        self.size = size
        self.isDisabled = isDisabled
        self.hasMultipleTargets = hasMultipleTargets
    }

    var body: some View {
        ZStack {
            // Background - adaptive for dark mode
            RoundedRectangle(cornerRadius: size * 0.2)
                .fill(Color.habitumCardBackground)
                .frame(width: size, height: size)

            // Progress fill - opacity based on progress
            if hasMultipleTargets {
                RoundedRectangle(cornerRadius: size * 0.2)
                    .fill(color.opacity(progress))
                    .frame(width: size, height: size)
            } else {
                // For single-target habits, use binary completion
                RoundedRectangle(cornerRadius: size * 0.2)
                    .fill(isCompleted ? color : (isDisabled ? Color.habitumTextSecondary.opacity(0.15) : color.opacity(0.2)))
                    .frame(width: size, height: size)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    VStack {
        HabitGridView(
            habit: Habit.previewList[0],
            completions: [:],
            completionProgress: nil,
            selectedDate: Date(),
            onDotTap: { _ in }
        )
    }
    .padding()
    .background(Color.habitumBackground)
}
