//
//  IconPickerView.swift
//  Habitum
//
//  SF Symbols icon picker for habits
//

import SwiftUI

struct IconPickerView: View {
    @Binding var selectedIcon: String
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    // Categorized SF Symbols for habits
    private let iconCategories: [(String, [String])] = [
        ("Popular", [
            "star.fill", "heart.fill", "checkmark.circle.fill", "flag.fill",
            "bolt.fill", "flame.fill", "leaf.fill", "drop.fill"
        ]),
        ("Health & Fitness", [
            "figure.run", "figure.walk", "figure.yoga", "figure.strengthtraining.traditional",
            "figure.cooldown", "figure.pool.swim", "figure.outdoor.cycle", "dumbbell.fill",
            "heart.circle.fill", "lungs.fill", "brain.head.profile", "bed.double.fill"
        ]),
        ("Food & Drink", [
            "cup.and.saucer.fill", "mug.fill", "wineglass.fill", "fork.knife",
            "carrot.fill", "leaf.fill", "drop.fill", "takeoutbag.and.cup.and.straw.fill"
        ]),
        ("Learning", [
            "book.fill", "book.closed.fill", "books.vertical.fill", "newspaper.fill",
            "graduationcap.fill", "pencil", "highlighter", "text.book.closed.fill"
        ]),
        ("Productivity", [
            "checkmark.seal.fill", "target", "chart.bar.fill", "chart.line.uptrend.xyaxis",
            "calendar", "clock.fill", "alarm.fill", "timer"
        ]),
        ("Mindfulness", [
            "sparkles", "moon.stars.fill", "sun.max.fill", "cloud.fill",
            "wind", "leaf.circle.fill", "figure.mind.and.body", "brain"
        ]),
        ("Social", [
            "person.fill", "person.2.fill", "person.3.fill", "phone.fill",
            "envelope.fill", "bubble.left.fill", "hand.wave.fill", "gift.fill"
        ]),
        ("Creativity", [
            "paintbrush.fill", "pencil.tip", "camera.fill", "music.note",
            "guitars.fill", "pianokeys", "film.fill", "theatermasks.fill"
        ]),
        ("Finance", [
            "dollarsign.circle.fill", "creditcard.fill", "banknote.fill", "chart.pie.fill",
            "wallet.pass.fill", "building.columns.fill", "percent", "arrow.up.right"
        ]),
        ("Home", [
            "house.fill", "bed.double.fill", "bathtub.fill", "washer.fill",
            "refrigerator.fill", "lightbulb.fill", "fan.fill", "leaf.fill"
        ]),
        ("Nature", [
            "sun.max.fill", "moon.fill", "cloud.sun.fill", "snowflake",
            "drop.fill", "flame.fill", "leaf.fill", "tree.fill"
        ]),
        ("Objects", [
            "bag.fill", "cart.fill", "briefcase.fill", "suitcase.fill",
            "key.fill", "lock.fill", "bell.fill", "megaphone.fill"
        ])
    ]

    private var filteredCategories: [(String, [String])] {
        if searchText.isEmpty {
            return iconCategories
        }

        return iconCategories.compactMap { category, icons in
            let filtered = icons.filter { $0.localizedCaseInsensitiveContains(searchText) }
            return filtered.isEmpty ? nil : (category, filtered)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    ForEach(filteredCategories, id: \.0) { category, icons in
                        VStack(alignment: .leading, spacing: 12) {
                            Text(category)
                                .font(.headline)
                                .foregroundColor(.habitumTextPrimary)
                                .padding(.horizontal, 20)

                            LazyVGrid(
                                columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6),
                                spacing: 12
                            ) {
                                ForEach(icons, id: \.self) { icon in
                                    iconButton(icon)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }
                .padding(.vertical, 16)
            }
            .background(Color.habitumBackground)
            .navigationTitle(String(localized: "Choose Icon"))
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: String(localized: "Search icons")
            )
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Done")) {
                        dismiss()
                    }
                }
            }
        }
    }

    private func iconButton(_ icon: String) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedIcon = icon
            }

            let impactLight = UIImpactFeedbackGenerator(style: .light)
            impactLight.impactOccurred()
        } label: {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(selectedIcon == icon ? .white : .habitumTextPrimary)
                .frame(width: 48, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(selectedIcon == icon ? Color.habitumAccent : Color.habitumCardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(
                            selectedIcon == icon ? Color.habitumAccent : Color.clear,
                            lineWidth: 2
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    IconPickerView(selectedIcon: .constant("star.fill"))
}
