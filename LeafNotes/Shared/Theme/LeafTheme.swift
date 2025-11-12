//
//  LeafTheme.swift
//  LeafNotes
//
//  Olive Garden Feast Color Palette with Dark Mode Support
//

import SwiftUI

// MARK: - Theme Manager

@MainActor
class ThemeManager: ObservableObject {
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }

    init() {
        self.isDarkMode = UserDefaults.standard.bool(forKey: "isDarkMode")
    }

    func toggleTheme() {
        isDarkMode.toggle()
    }
}

// MARK: - Color Scheme Protocol

protocol ColorScheme {
    var background: Color { get }
    var cardBackground: Color { get }
    var primaryText: Color { get }
    var secondaryText: Color { get }
    var primaryButton: Color { get }
    var secondaryButton: Color { get }
    var accent: Color { get }
    var shadow: Color { get }
}

// MARK: - Light Theme

struct LightColorScheme: ColorScheme {
    let background = Color(hex: "FEFAE0")        // Cream
    let cardBackground = Color.white
    let primaryText = Color(hex: "283618")       // Deep Olive
    let secondaryText = Color(hex: "606C38")     // Earthy Green
    let primaryButton = Color(hex: "DDA15E")     // Golden Sand
    let secondaryButton = Color(hex: "606C38")   // Earthy Green
    let accent = Color(hex: "BC6C25")            // Burnt Amber
    let shadow = Color(hex: "606C38")            // Earthy Green
}

// MARK: - Dark Theme

struct DarkColorScheme: ColorScheme {
    let background = Color(hex: "1A1F14")        // Dark Olive
    let cardBackground = Color(hex: "283618")    // Deep Olive
    let primaryText = Color(hex: "FEFAE0")       // Cream
    let secondaryText = Color(hex: "DDA15E")     // Golden Sand
    let primaryButton = Color(hex: "DDA15E")     // Golden Sand
    let secondaryButton = Color(hex: "606C38")   // Earthy Green
    let accent = Color(hex: "BC6C25")            // Burnt Amber
    let shadow = Color.black                     // Pure Black
}

// MARK: - Theme Access

struct LeafTheme {
    // MARK: - Legacy Colors (for backwards compatibility)

    /// Cream background (#FEFAE0)
    static let cream = Color(hex: "FEFAE0")

    /// Deep Olive text and navigation (#283618)
    static let deepOlive = Color(hex: "283618")

    /// Golden Sand primary buttons (#DDA15E)
    static let goldenSand = Color(hex: "DDA15E")

    /// Burnt Amber highlights and accents (#BC6C25)
    static let burntAmber = Color(hex: "BC6C25")

    /// Earthy Green secondary UI (#606C38)
    static let earthyGreen = Color(hex: "606C38")

    // MARK: - Dynamic Colors (Theme-aware)

    static func background(isDarkMode: Bool) -> Color {
        isDarkMode ? DarkColorScheme().background : LightColorScheme().background
    }

    static func cardBackground(isDarkMode: Bool) -> Color {
        isDarkMode ? DarkColorScheme().cardBackground : LightColorScheme().cardBackground
    }

    static func primaryText(isDarkMode: Bool) -> Color {
        isDarkMode ? DarkColorScheme().primaryText : LightColorScheme().primaryText
    }

    static func secondaryText(isDarkMode: Bool) -> Color {
        isDarkMode ? DarkColorScheme().secondaryText : LightColorScheme().secondaryText
    }

    static func primaryButton(isDarkMode: Bool) -> Color {
        isDarkMode ? DarkColorScheme().primaryButton : LightColorScheme().primaryButton
    }

    static func accent(isDarkMode: Bool) -> Color {
        isDarkMode ? DarkColorScheme().accent : LightColorScheme().accent
    }

    static func shadow(isDarkMode: Bool) -> Color {
        isDarkMode ? DarkColorScheme().shadow : LightColorScheme().shadow
    }

    // MARK: - Typography

    static func roundedFont(size: CGFloat, weight: Font.Weight = .medium) -> Font {
        return .system(size: size, weight: weight, design: .rounded)
    }

    // MARK: - Animations

    static let springAnimation = Animation.spring(response: 0.5, dampingFraction: 0.7)

    // MARK: - Shadows

    static func cardShadow(opacity: Double = 0.1) -> some View {
        return Rectangle()
            .fill(Color.black.opacity(opacity))
            .blur(radius: 10)
    }
}

// MARK: - Color Extension for Hex

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Modifiers

struct GlassyCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(LeafTheme.cream.opacity(0.9))
                    .shadow(color: LeafTheme.earthyGreen.opacity(0.2), radius: 8, x: 0, y: 4)
            )
    }
}

struct PrimaryButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(LeafTheme.roundedFont(size: 17, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(LeafTheme.goldenSand)
                    .shadow(color: LeafTheme.burntAmber.opacity(0.3), radius: 4, x: 0, y: 2)
            )
    }
}

extension View {
    func glassyCard() -> some View {
        modifier(GlassyCard())
    }

    func primaryButton() -> some View {
        modifier(PrimaryButton())
    }
}
