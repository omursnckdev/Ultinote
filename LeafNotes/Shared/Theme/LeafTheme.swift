//
//  LeafTheme.swift
//  LeafNotes
//
//  Olive Garden Feast Color Palette
//

import SwiftUI

struct LeafTheme {
    // MARK: - Colors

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
