import SwiftUI

// MARK: - App Theme (matching Figma caffeine-theme.css)

struct AppTheme {
    // Primary brand colors
    static let brand = Color(hex: "C8A96E")       // warm gold/amber
    static let brandDark = Color(hex: "8B6914")
    static let brandLight = Color(hex: "F5E6C8")
    
    // Background
    static let bgPrimary = Color(hex: "0F0F0F")    // near black
    static let bgSecondary = Color(hex: "1A1A1A")  // dark card bg
    static let bgTertiary = Color(hex: "252525")   // slightly lighter
    static let bgCard = Color(hex: "1E1E1E")
    
    // Text
    static let textPrimary = Color(hex: "F5F5F5")
    static let textSecondary = Color(hex: "A3A3A3")
    static let textMuted = Color(hex: "737373")
    
    // Status colors
    static let statusGood = Color(hex: "22C55E")
    static let statusWarn = Color(hex: "F59E0B")
    static let statusBad = Color(hex: "EF4444")
    
    // Accent
    static let accent = Color(hex: "C8A96E")
    static let accentBlue = Color(hex: "3B82F6")
    
    // Border
    static let border = Color(hex: "2A2A2A")
    static let borderLight = Color(hex: "333333")
    
    // Tab bar
    static let tabBarBg = Color(hex: "141414")
}

// MARK: - Typography

struct AppFont {
    static func title(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    static func headline(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    static func caption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func large(_ size: CGFloat = 48) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
}
