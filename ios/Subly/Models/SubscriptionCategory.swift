//
//  SubscriptionCategory.swift
//  Subly
//

import SwiftUI

/// A category for a subscription, each with its own color and SF Symbol.
enum SubscriptionCategory: String, Codable, CaseIterable, Identifiable {
    case streaming
    case music
    case gaming
    case productivity
    case fitness
    case news
    case cloud
    case shopping
    case education
    case finance
    case utilities
    case food
    case other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .streaming: return "Streaming"
        case .music: return "Music"
        case .gaming: return "Gaming"
        case .productivity: return "Productivity"
        case .fitness: return "Fitness"
        case .news: return "News"
        case .cloud: return "Cloud & Storage"
        case .shopping: return "Shopping"
        case .education: return "Education"
        case .finance: return "Finance"
        case .utilities: return "Utilities"
        case .food: return "Food & Drink"
        case .other: return "Other"
        }
    }

    var symbol: String {
        switch self {
        case .streaming: return "play.tv.fill"
        case .music: return "music.note"
        case .gaming: return "gamecontroller.fill"
        case .productivity: return "briefcase.fill"
        case .fitness: return "figure.run"
        case .news: return "newspaper.fill"
        case .cloud: return "cloud.fill"
        case .shopping: return "cart.fill"
        case .education: return "graduationcap.fill"
        case .finance: return "banknote.fill"
        case .utilities: return "bolt.fill"
        case .food: return "fork.knife"
        case .other: return "square.grid.2x2.fill"
        }
    }

    var color: Color {
        switch self {
        case .streaming: return Color(hex: 0xFF5A5F)
        case .music: return Color(hex: 0x4ADE80)
        case .gaming: return Color(hex: 0xA855F7)
        case .productivity: return Color(hex: 0x3B82F6)
        case .fitness: return Color(hex: 0xF97316)
        case .news: return Color(hex: 0xFBBF24)
        case .cloud: return Color(hex: 0x22D3EE)
        case .shopping: return Color(hex: 0xEC4899)
        case .education: return Color(hex: 0x6366F1)
        case .finance: return Color(hex: 0x10B981)
        case .utilities: return Color(hex: 0x14B8A6)
        case .food: return Color(hex: 0xEF7C4C)
        case .other: return Color(hex: 0x94A3B8)
        }
    }
}
