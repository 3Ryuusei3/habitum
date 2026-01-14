//
//  DaySelectorView.swift
//  Habitum
//
//  Horizontal scrollable day selector with "Today" button
//

import SwiftUI

struct DaySelectorView: View {
    @Binding var selectedDate: Date
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var dates: [Date] = []
    @State private var hasScrolledToToday = false
    @State private var refreshTrigger = UUID()

    var onTodayTapped: (() -> Void)?

    private let calendar = Calendar.current

    private var today: Date {
        calendar.startOfDay(for: Date())
    }

    private var isSelectedToday: Bool {
        calendar.isDateInToday(selectedDate)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header with "Today" button
            HStack {
                Spacer()

                // Today button
                Button {
                    // Use the ViewModel's selectDate method to properly load completions
                    habitsViewModel.selectDate(today)

                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedDate = today
                    }

                    let impactLight = UIImpactFeedbackGenerator(style: .light)
                    impactLight.impactOccurred()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.caption)
                        Text(String(localized: "Hoy"))
                            .font(.custom("Georgia", size: 13))
                            .fontWeight(.medium)
                    }
                    .foregroundColor(isSelectedToday ? .habitumTextSecondary : .habitumAccent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(isSelectedToday ? Color.habitumCardBackground : Color.habitumAccent.opacity(0.15))
                    )
                }
                .buttonStyle(.plain)
                .disabled(isSelectedToday)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)

            // Day selector scroll
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(dates, id: \.self) { date in
                            DayButton(
                                date: date,
                                isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                                isToday: calendar.isDateInToday(date),
                                habitsWithCompletions: habitsViewModel.getCompletions(for: date).filter { $0.habit.shouldShowOn(date: date) }
                            )
                            .id("\(date)-\(refreshTrigger)")
                            .task {
                                // Load completions for this date if not already loaded
                                let dateStart = calendar.startOfDay(for: date)
                                if habitsViewModel.allCompletions[dateStart] == nil {
                                    await habitsViewModel.loadCompletionsForDate(date)
                                }
                            }
                            .onTapGesture {
                                // Only allow selecting dates up to today
                                let dateStart = calendar.startOfDay(for: date)
                                let todayStart = calendar.startOfDay(for: Date())
                                guard dateStart <= todayStart else { return }

                                // Use the ViewModel's selectDate method to properly load completions
                                habitsViewModel.selectDate(date)

                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedDate = date
                                }

                                let impactLight = UIImpactFeedbackGenerator(style: .light)
                                impactLight.impactOccurred()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8) // Extra space for shadows and larger cards (top and bottom)
                }
                .onAppear {
                    generateDates()

                    if !hasScrolledToToday {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            withAnimation(.easeOut(duration: 0.5)) {
                                proxy.scrollTo(today, anchor: .center)
                            }
                            hasScrolledToToday = true
                        }
                    }
                }
                .onChange(of: selectedDate) { _, newDate in
                    // Ensure completions are loaded when date changes from outside
                    let dateStart = calendar.startOfDay(for: newDate)
                    if habitsViewModel.allCompletions[dateStart] == nil {
                        Task {
                            await habitsViewModel.loadCompletionsForDate(newDate)
                            habitsViewModel.selectDate(newDate)
                        }
                    } else {
                        habitsViewModel.selectDate(newDate)
                    }

                    if dates.contains(where: { calendar.isDate($0, inSameDayAs: newDate) }) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            proxy.scrollTo(newDate, anchor: .center)
                        }
                    }
                }
                .onChange(of: habitsViewModel.allCompletions) { _, _ in
                    // Force refresh when completions change
                    refreshTrigger = UUID()
                }
                .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("HabitCompletionChanged"))) { _ in
                    // Force refresh when completion changes
                    refreshTrigger = UUID()
                }
            }
        }
    }

    private func generateDates() {
        let today = calendar.startOfDay(for: Date())
        var allDates: [Date] = []

        // Only past dates up to today, starting from today
        for i in (0...60).reversed() {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                let dateStart = calendar.startOfDay(for: date)
                // Only include dates up to today
                if dateStart <= today {
                    allDates.append(dateStart)
                }
            }
        }

        dates = allDates
    }
}

// MARK: - Day Button
struct DayButton: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let habitsWithCompletions: [HabitWithCompletion]

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 3) {
            // Weekday name - uppercase, serif font
            Text(date.shortWeekdayName.uppercased())
                .font(.custom("Georgia", size: 11))
                .foregroundColor(isSelected ? .white : .habitumTextSecondary)

            // Day number - serif font, much larger
            Text("\(date.dayOfMonth)")
                .font(.custom("Georgia", size: 28))
                .fontWeight(isSelected ? .bold : .medium)
                .foregroundColor(isSelected ? .white : (isToday ? .habitumAccent : .habitumTextPrimary))

            // Completion dots for habits
            if !habitsWithCompletions.isEmpty {
                VStack(spacing: 2) {
                    // First row - up to 3 dots
                    HStack(spacing: 2) {
                        ForEach(Array(habitsWithCompletions.prefix(3)), id: \.id) { habitWithCompletion in
                            let isCompleted = habitWithCompletion.completion?.isCompleted ?? false
                            Circle()
                                .fill(isCompleted ? habitWithCompletion.habit.swiftUIColor : Color.clear)
                                .overlay(
                                    Circle()
                                        .stroke(habitWithCompletion.habit.swiftUIColor, lineWidth: 1.2)
                                )
                                .frame(width: 4.5, height: 4.5)
                        }
                    }
                    
                    // Second row - next 3 dots or "+" indicator
                    if habitsWithCompletions.count > 3 {
                        HStack(spacing: 2) {
                            ForEach(Array(habitsWithCompletions.dropFirst(3).prefix(3)), id: \.id) { habitWithCompletion in
                                let isCompleted = habitWithCompletion.completion?.isCompleted ?? false
                                Circle()
                                    .fill(isCompleted ? habitWithCompletion.habit.swiftUIColor : Color.clear)
                                    .overlay(
                                        Circle()
                                            .stroke(habitWithCompletion.habit.swiftUIColor, lineWidth: 1.2)
                                    )
                                    .frame(width: 4.5, height: 4.5)
                            }
                            if habitsWithCompletions.count > 6 {
                                Text("+")
                                    .font(.system(size: 7, weight: .medium))
                                    .foregroundColor(isSelected ? .white.opacity(0.6) : .habitumTextSecondary.opacity(0.5))
                            }
                        }
                    }
                }
            } else {
                // Empty circle if no habits
                Circle()
                    .stroke(
                        isSelected ? Color.white.opacity(0.6) : Color.habitumTextSecondary.opacity(0.3),
                        lineWidth: 1.5
                    )
                    .frame(width: 6, height: 6)
            }
        }
        .frame(width: 56, height: 88)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected ? Color.habitumPrimary : Color.habitumCardBackground)
                .shadow(
                    color: isSelected ? Color.habitumPrimary.opacity(0.4) : Color.black.opacity(0.08),
                    radius: isSelected ? 8 : 4,
                    x: 0,
                    y: isSelected ? 4 : 2
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    isToday && !isSelected ? Color.habitumAccent : Color.clear,
                    lineWidth: 2
                )
        )
    }
}

// MARK: - Preview
#Preview {
    VStack {
        DaySelectorView(selectedDate: .constant(Date()))
    }
    .padding(.vertical, 20)
    .background(Color.habitumBackground)
}
