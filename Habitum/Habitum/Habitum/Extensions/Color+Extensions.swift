//
//  Color+Extensions.swift
//  Habitum
//
//  Color extensions for hex conversion and app theme
//

import SwiftUI

extension Color {
    // MARK: - Hex Initialization

    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }

        let length = hexSanitized.count

        switch length {
        case 6:
            self.init(
                red: Double((rgb & 0xFF0000) >> 16) / 255.0,
                green: Double((rgb & 0x00FF00) >> 8) / 255.0,
                blue: Double(rgb & 0x0000FF) / 255.0
            )
        case 8:
            self.init(
                red: Double((rgb & 0xFF000000) >> 24) / 255.0,
                green: Double((rgb & 0x00FF0000) >> 16) / 255.0,
                blue: Double((rgb & 0x0000FF00) >> 8) / 255.0,
                opacity: Double(rgb & 0x000000FF) / 255.0
            )
        default:
            return nil
        }
    }

    // MARK: - Hex String

    var hexString: String {
        guard let components = UIColor(self).cgColor.components else {
            return "#000000"
        }

        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)

        return String(format: "#%02X%02X%02X", r, g, b)
    }
}

// MARK: - App Theme Colors
extension Color {
    // Primary brand colors - adaptive for dark mode
    static let habitumPrimary = adaptiveColor(
        light: Color(hex: "#1A1A2E") ?? .primary,
        dark: Color(hex: "#2A2A4E") ?? .primary
    )
    static let habitumAccent = Color(hex: "#5B7FFF") ?? .blue

    // Background colors (from Assets.xcassets - already adaptive)
    static let habitumBackground = Color("Background")
    static let habitumCardBackground = Color("CardBackground")

    // Semantic colors
    static let habitumSuccess = Color(hex: "#4CAF50") ?? .green
    static let habitumWarning = Color(hex: "#FFB74D") ?? .orange
    static let habitumError = Color(hex: "#EF5350") ?? .red

    // Text colors (from Assets.xcassets - already adaptive)
    static let habitumTextPrimary = Color("TextPrimary")
    static let habitumTextSecondary = Color("TextSecondary")

    // Habit colors palette
    static let habitColors: [Color] = [
        Color(hex: "#5B7FFF")!, // Blue
        Color(hex: "#4FC3F7")!, // Light Blue
        Color(hex: "#4CAF50")!, // Green
        Color(hex: "#8BC34A")!, // Light Green
        Color(hex: "#FFB74D")!, // Orange
        Color(hex: "#FF8A65")!, // Deep Orange
        Color(hex: "#EF5350")!, // Red
        Color(hex: "#EC407A")!, // Pink
        Color(hex: "#AB47BC")!, // Purple
        Color(hex: "#7E57C2")!, // Deep Purple
        Color(hex: "#78909C")!, // Blue Grey
        Color(hex: "#8D6E63")!, // Brown
    ]

    static let habitColorHexes: [String] = [
        "#5B7FFF",
        "#4FC3F7",
        "#4CAF50",
        "#8BC34A",
        "#FFB74D",
        "#FF8A65",
        "#EF5350",
        "#EC407A",
        "#AB47BC",
        "#7E57C2",
        "#78909C",
        "#8D6E63",
    ]
}

// MARK: - Color Scheme Adaptive
extension Color {
    static func adaptiveColor(light: Color, dark: Color) -> Color {
        return Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
        })
    }
}
