import Foundation
import SwiftUI

// MARK: - Caffeine Entry

struct CaffeineEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var drinkName: String
    var drinkType: DrinkType
    var caffeineAmount: Double
    var servingSize: Double
    var timestamp: Date
    var notes: String?

    var timeString: String {
        let f = DateFormatter(); f.timeStyle = .short; return f.string(from: timestamp)
    }
    var dateString: String {
        let f = DateFormatter(); f.dateStyle = .medium; return f.string(from: timestamp)
    }
}

// MARK: - Drink Type

enum DrinkType: String, CaseIterable, Codable {
    case coffee = "Coffee", espresso = "Espresso", tea = "Tea"
    case energyDrink = "Energy Drink", soda = "Soda", other = "Other"

    var icon: String {
        switch self {
        case .coffee, .espresso: return "☕"
        case .tea: return "🍵"
        case .energyDrink: return "⚡"
        case .soda: return "🥤"
        case .other: return "🫗"
        }
    }
    var defaultCaffeine: Double {
        switch self {
        case .coffee: return 95; case .espresso: return 63; case .tea: return 47
        case .energyDrink: return 150; case .soda: return 34; case .other: return 80
        }
    }
    var color: Color {
        switch self {
        case .coffee:      return Color(hex: "8B6914")
        case .espresso:    return Color(hex: "5C3D11")
        case .tea:         return Color(hex: "4A7C59")
        case .energyDrink: return Color(hex: "2563EB")
        case .soda:        return Color(hex: "DC2626")
        case .other:       return Color(hex: "7C3AED")
        }
    }
}

// MARK: - Drink Preset

struct DrinkPreset: Identifiable {
    let id = UUID()
    let name: String; let type: DrinkType; let caffeine: Double; let serving: String
}

extension DrinkPreset {
    static let presets: [DrinkPreset] = [
        DrinkPreset(name: "Espresso Shot",  type: .espresso,    caffeine: 63,  serving: "1 oz"),
        DrinkPreset(name: "Drip Coffee",    type: .coffee,      caffeine: 95,  serving: "8 oz"),
        DrinkPreset(name: "Latte",          type: .coffee,      caffeine: 128, serving: "12 oz"),
        DrinkPreset(name: "Cappuccino",     type: .espresso,    caffeine: 63,  serving: "6 oz"),
        DrinkPreset(name: "Cold Brew",      type: .coffee,      caffeine: 155, serving: "12 oz"),
        DrinkPreset(name: "Green Tea",      type: .tea,         caffeine: 28,  serving: "8 oz"),
        DrinkPreset(name: "Black Tea",      type: .tea,         caffeine: 47,  serving: "8 oz"),
        DrinkPreset(name: "Red Bull",       type: .energyDrink, caffeine: 80,  serving: "8.4 oz"),
        DrinkPreset(name: "Monster",        type: .energyDrink, caffeine: 160, serving: "16 oz"),
        DrinkPreset(name: "Diet Coke",      type: .soda,        caffeine: 46,  serving: "12 oz"),
    ]
}

// MARK: - Wellness Log
// Stored once per day — sleep, energy levels correlated with caffeine data

struct WellnessLog: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var sleepQuality: Int?     // 1–5 how well they slept last night
    var morningEnergy: Int?    // 1–5
    var afternoonEnergy: Int?  // 1–5
    var notes: String?

    var averageScore: Double? {
        let vals = [sleepQuality, morningEnergy, afternoonEnergy].compactMap { $0 }
        guard !vals.isEmpty else { return nil }
        return Double(vals.reduce(0, +)) / Double(vals.count)
    }
}

// MARK: - App Settings

struct AppSettings: Codable {
    var dailyLimit: Double      = 400
    var sleepCutoffHour: Int    = 22
    var notificationsEnabled: Bool = true
    var halfLifeHours: Double   = 5.0
    var hydrationReminders: Bool = true
    var morningBriefing: Bool    = true
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a,r,g,b) = (255, (int>>8)*17, (int>>4 & 0xF)*17, (int & 0xF)*17)
        case 6:  (a,r,g,b) = (255, int>>16, int>>8 & 0xFF, int & 0xFF)
        case 8:  (a,r,g,b) = (int>>24, int>>16 & 0xFF, int>>8 & 0xFF, int & 0xFF)
        default: (a,r,g,b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}
