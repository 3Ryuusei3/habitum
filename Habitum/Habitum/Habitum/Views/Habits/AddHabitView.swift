//
//  AddHabitView.swift
//  Habitum
//
//  Sheet view for creating a new habit
//

import SwiftUI

struct AddHabitView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selectedIcon = "star.fill"
    @State private var selectedColor = "#5B7FFF"
    @State private var frequencyType: FrequencyType = .daily
    @State private var selectedDays: Set<DayOfWeek> = []
    @State private var frequencyTimes = 1
    @State private var timeOfDay: TimeOfDay = .anytime
    @State private var hasScheduledTime = false
    @State private var scheduledTime = Date()
    @State private var startDate = Date()
    @State private var endDate: Date? = nil
    @State private var hasEndDate = false

    @State private var showIconPicker = false
    @State private var showStartDatePicker = false
    @State private var showEndDatePicker = false

    private var canSave: Bool {
        !name.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Preview card
                    previewCard

                    // Name input
                    nameSection

                    // Icon and Color
                    iconColorSection

                    // Start and End Date
                    dateRangeSection

                    // Frequency
                    frequencySection

                    // Time of day
                    timeSection
                }
                .padding(20)
            }
            .background(Color.habitumBackground)
            .navigationTitle(String(localized: "New Habit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancel")) {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Save")) {
                        saveHabit()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                }
            }
        }
        .sheet(isPresented: $showIconPicker) {
            IconPickerView(selectedIcon: $selectedIcon)
        }
        .sheet(isPresented: $showStartDatePicker) {
            NavigationStack {
                VStack {
                    DatePicker(
                        "Start Date",
                        selection: $startDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .padding()
                    Spacer()
                }
                .navigationTitle("Start Date")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            showStartDatePicker = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showEndDatePicker) {
            NavigationStack {
                VStack {
                    DatePicker(
                        "End Date",
                        selection: Binding(
                            get: { endDate ?? Date() },
                            set: { endDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .padding()
                    Spacer()
                }
                .navigationTitle("End Date")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            showEndDatePicker = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .alert(
            String(localized: "Error"),
            isPresented: $habitsViewModel.showError,
            actions: {
                Button("OK", role: .cancel) {
                    habitsViewModel.dismissError()
                }
            },
            message: {
                Text(habitsViewModel.errorMessage ?? "")
            }
        )
    }

    // MARK: - Preview Card
    private var previewCard: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill((Color(hex: selectedColor) ?? .blue).opacity(0.15))
                    .frame(width: 48, height: 48)

                Image(systemName: selectedIcon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(hex: selectedColor) ?? .blue)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(name.isEmpty ? String(localized: "Habit name") : name)
                    .font(.headline)
                    .foregroundColor(name.isEmpty ? .habitumTextSecondary : .habitumTextPrimary)

                Text(timeOfDay.localizedName)
                    .font(.caption)
                    .foregroundColor(.habitumTextSecondary)
            }

            Spacer()

            Circle()
                .stroke(Color.habitumTextSecondary.opacity(0.3), lineWidth: 2)
                .frame(width: 24, height: 24)
        }
        .habitCardStyle()
    }

    // MARK: - Name Section
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Name")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.habitumTextSecondary)

            TextField(String(localized: "e.g., Read, Exercise, Meditate"), text: $name)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.habitumCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    // MARK: - Icon & Color Section
    private var iconColorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Appearance")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.habitumTextSecondary)

            HStack(spacing: 16) {
                // Icon picker button
                Button {
                    showIconPicker = true
                } label: {
                    HStack {
                        Image(systemName: selectedIcon)
                            .font(.title2)
                            .foregroundColor(Color(hex: selectedColor) ?? .blue)

                        Text("Icon")
                            .foregroundColor(.habitumTextPrimary)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.habitumTextSecondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.habitumCardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            // Color picker
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Color.habitColorHexes, id: \.self) { hex in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedColor = hex
                            }
                        } label: {
                            Circle()
                                .fill(Color(hex: hex) ?? .blue)
                                .frame(width: 36, height: 36)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: selectedColor == hex ? 3 : 0)
                                        .padding(2)
                                )
                                .overlay(
                                    Circle()
                                        .stroke(Color(hex: hex) ?? .blue, lineWidth: selectedColor == hex ? 2 : 0)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }

    // MARK: - Frequency Section
    private var frequencySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Frequency")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.habitumTextSecondary)

            // Frequency type picker - using buttons instead of segmented
            VStack(spacing: 8) {
                ForEach(FrequencyType.allCases, id: \.self) { type in
                    Button {
                        withAnimation {
                            frequencyType = type
                        }
                    } label: {
                        HStack {
                            Text(type.localizedName)
                                .font(.subheadline)
                                .foregroundColor(frequencyType == type ? .habitumTextPrimary : .habitumTextSecondary)
                            Spacer()
                            if frequencyType == type {
                                Image(systemName: "checkmark")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(Color(hex: selectedColor) ?? .blue)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(frequencyType == type
                                      ? (Color(hex: selectedColor) ?? .blue).opacity(0.15)
                                      : Color.habitumCardBackground)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Additional options based on frequency type
            switch frequencyType {
            case .specificDays:
                // Day selector
                HStack(spacing: 8) {
                    ForEach(DayOfWeek.allCases) { day in
                        Button {
                            if selectedDays.contains(day) {
                                selectedDays.remove(day)
                            } else {
                                selectedDays.insert(day)
                            }
                        } label: {
                            Text(day.shortName.prefix(1))
                                .font(.caption)
                                .fontWeight(.medium)
                                .frame(width: 36, height: 36)
                                .background(
                                    Circle()
                                        .fill(selectedDays.contains(day)
                                              ? (Color(hex: selectedColor) ?? .blue)
                                              : Color.habitumCardBackground)
                                )
                                .foregroundColor(selectedDays.contains(day) ? .white : .habitumTextPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                }

            case .timesPerDay, .timesPerWeek:
                // Times stepper
                Stepper(
                    "\(frequencyTimes) \(frequencyType == .timesPerDay ? String(localized: "times per day") : String(localized: "times per week"))",
                    value: $frequencyTimes,
                    in: 1...20
                )
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.habitumCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            case .daily:
                EmptyView()
            }
        }
    }

    // MARK: - Time Section
    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Time of Day")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.habitumTextSecondary)

            // Time of day picker
            HStack(spacing: 8) {
                ForEach(TimeOfDay.allCases, id: \.self) { time in
                    Button {
                        withAnimation {
                            timeOfDay = time
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: time.icon)
                                .font(.title3)
                            Text(time.localizedName)
                                .font(.caption2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(timeOfDay == time
                                      ? (Color(hex: selectedColor) ?? .blue).opacity(0.15)
                                      : Color.habitumCardBackground)
                        )
                        .foregroundColor(timeOfDay == time
                                        ? (Color(hex: selectedColor) ?? .blue)
                                        : .habitumTextSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Specific time toggle
            Toggle(isOn: $hasScheduledTime) {
                HStack {
                    Image(systemName: "clock")
                    Text("Set specific time")
                }
                .font(.subheadline)
            }
            .tint(Color(hex: selectedColor) ?? .blue)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.habitumCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            if hasScheduledTime {
                DatePicker(
                    "Time",
                    selection: $scheduledTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - Date Range Section
    private var dateRangeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Date Range")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.habitumTextSecondary)

            HStack(spacing: 12) {
                // Start Date
                Button {
                    showStartDatePicker = true
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Start")
                            .font(.caption)
                            .foregroundColor(.habitumTextSecondary)
                        Text(startDate.formatted(as: "MMM d, yyyy"))
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.habitumTextPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.habitumCardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)

                // End Date
                Button {
                    if hasEndDate {
                        showEndDatePicker = true
                    } else {
                        withAnimation {
                            hasEndDate = true
                            endDate = Date()
                            showEndDatePicker = true
                        }
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("End")
                            .font(.caption)
                            .foregroundColor(.habitumTextSecondary)
                        if hasEndDate, let endDate = endDate {
                            HStack {
                                Text(endDate.formatted(as: "MMM d, yyyy"))
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.habitumTextPrimary)
                                Spacer()
                                Button {
                                    withAnimation {
                                        hasEndDate = false
                                        self.endDate = nil
                                    }
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.habitumTextSecondary)
                                }
                            }
                        } else {
                            Text("Optional")
                                .font(.subheadline)
                                .foregroundColor(.habitumTextSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.habitumCardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Save
    private func saveHabit() {
        guard let userId = authViewModel.userId else { return }

        let timeString: String? = hasScheduledTime
            ? scheduledTime.formatted(as: "HH:mm")
            : nil

        let habit = Habit(
            userId: userId,
            name: name,
            icon: selectedIcon,
            color: selectedColor,
            frequencyType: frequencyType,
            frequencyDays: Array(selectedDays).map { $0.rawValue },
            frequencyTimes: frequencyTimes,
            timeOfDay: timeOfDay,
            scheduledTime: timeString,
            targetValue: frequencyTimes,
            targetUnit: .times,
            startDate: startDate,
            endDate: hasEndDate ? endDate : nil
        )

        Task {
            await habitsViewModel.createHabit(habit)
            dismiss()
        }
    }
}

// MARK: - Preview
#Preview {
    AddHabitView()
        .environmentObject(AuthViewModel())
        .environmentObject(HabitsViewModel())
}
