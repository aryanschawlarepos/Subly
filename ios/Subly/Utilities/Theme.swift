//
//  Theme.swift
//  Subly
//

import SwiftUI

/// Centralized design tokens for the app's dark, premium aesthetic.
enum Theme {
    /// Deep charcoal app background.
    static let background = Color(hex: 0x0B0F14)
    /// Slightly elevated surface for cards.
    static let surface = Color(hex: 0x151B23)
    /// Higher elevation surface (e.g. sheet fields).
    static let surfaceHigh = Color(hex: 0x1D2530)
    /// Signature mint accent.
    static let accent = Color(hex: 0x4ADE80)
    /// Deeper emerald used for gradients.
    static let accentDeep = Color(hex: 0x10B981)
    /// Primary text.
    static let textPrimary = Color.white
    /// Secondary/dimmed text.
    static let textSecondary = Color(hex: 0x94A3B8)
    /// Subtle hairline / stroke.
    static let hairline = Color.white.opacity(0.07)

    /// Gradient used for the hero spend number and primary actions.
    static let accentGradient = LinearGradient(
        colors: [Color(hex: 0x6EE7B7), Color(hex: 0x10B981)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    /// Create a Color from a 24-bit hex integer, e.g. `Color(hex: 0x4ADE80)`.
    init(hex: UInt32, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}
