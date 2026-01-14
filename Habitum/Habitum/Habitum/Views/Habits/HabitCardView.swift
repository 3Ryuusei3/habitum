//
//  HabitCardView.swift
//  Habitum
//
//  Card view for displaying a single habit
//

import SwiftUI

struct HabitCardView: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    let habitWithCompletion: HabitWithCompletion

    @State private var isPressed = false
    @State private var showDetail = false
    @State private var completionScale: CGFloat = 1

    private var habit: Habit { habitWithCompletion.habit }
    private var isCompleted: Bool { habitWithCompletion.isCompleted }
    private var progress: Double { habitWithCompletion.progress }

    var body: some View {
        Button {
            Task {
                await habitsViewModel.toggleCompletion(for: habit)
            }

            // Haptic feedback
            let impactMed = UIImpactFeedbackGenerator(style: .medium)
            impactMed.impactOccurred()

            // Animation
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                completionScale = 1.2
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    completionScale = 1
                }
            }
        } label: {
            HStack(spacing: 16) {
                // Icon with progress ring
                iconView

                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(.habitumTextPrimary)

                    HStack(spacing: 8) {
                        // Time or status
                        if let time = habit.formattedScheduledTime {
                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                    .font(.caption2)
                                Text(time)
                            }
                            .font(.caption)
                            .foregroundColor(.habitumTextSecondary)
                        }

                        // Target
                        if habit.targetValue > 1 {
                            Text(habit.formattedTarget)
                                .font(.caption)
                                .foregroundColor(.habitumTextSecondary)
                        }
                    }
                }

                Spacer()

                // Progress indicator / Completion status
                progressIndicator
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isCompleted ? habit.swiftUIColor.opacity(0.2) : Color.habitumCardBackground)
                    .shadow(
                        color: .black.opacity(0.06),
                        radius: 8,
                        x: 0,
                        y: 4
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        isCompleted ? habit.swiftUIColor.opacity(0.3) : Color.clear,
                        lineWidth: 1.5
                    )
            )
            .scaleEffect(isPressed ? 0.98 : 1)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
        .contextMenu {
            Button {
                habitsViewModel.habitToEdit = habit
            } label: {
                Label(String(localized: "Editar"), systemImage: "pencil")
            }

            Button(role: .destructive) {
                Task {
                    await habitsViewModel.deleteHabit(habit)
                }
            } label: {
                Label(String(localized: "Eliminar"), systemImage: "trash")
            }
        }
        .sheet(item: $habitsViewModel.habitToEdit) { habit in
            EditHabitView(habit: habit)
        }
    }

    // MARK: - Icon View
    private var iconView: some View {
        ZStack {
            // Background circle
            Circle()
                .fill(habit.swiftUIColor.opacity(0.15))
                .frame(width: 48, height: 48)

            // Progress ring - always show for habits with targetValue > 1
            if habit.targetValue > 1 {
                Circle()
                    .stroke(habit.swiftUIColor.opacity(0.2), lineWidth: 3)
                    .frame(width: 48, height: 48)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        habit.swiftUIColor,
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: 48, height: 48)
                    .rotationEffect(.degrees(-90))
            } else if isCompleted {
                // For single-target habits, show border when completed
                Circle()
                    .stroke(habit.swiftUIColor, lineWidth: 3)
                    .frame(width: 48, height: 48)
            }

            // Icon - always show habit icon, not checkmark
            Image(systemName: habit.icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(habit.swiftUIColor)
                .scaleEffect(completionScale)
        }
    }

    // MARK: - Progress Indicator
    @ViewBuilder
    private var progressIndicator: some View {
        if isCompleted {
            // Completed checkmark
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundColor(habit.swiftUIColor)
                .scaleEffect(completionScale)
        } else if habit.targetValue > 1 {
            // Progress text
            VStack(alignment: .trailing, spacing: 2) {
                Text(habitWithCompletion.progressText)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.habitumTextPrimary)

                // Mini progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.habitumTextSecondary.opacity(0.2))

                        RoundedRectangle(cornerRadius: 2)
                            .fill(habit.swiftUIColor)
                            .frame(width: geometry.size.width * progress)
                    }
                }
                .frame(width: 40, height: 4)
            }
        } else {
            // Empty circle for tap to complete
            Circle()
                .stroke(Color.habitumTextSecondary.opacity(0.3), lineWidth: 2)
                .frame(width: 24, height: 24)
        }
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        HabitCardView(habitWithCompletion: .previewRead)
        HabitCardView(habitWithCompletion: .previewDrinkWater)
        HabitCardView(habitWithCompletion: .previewPushups)
    }
    .padding()
    .background(Color.habitumBackground)
    .environmentObject(HabitsViewModel.preview)
}
