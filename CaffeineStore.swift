import Foundation
import SwiftUI
import Combine

class CaffeineStore: ObservableObject {
    @Published var entries: [CaffeineEntry] = []
    @Published var settings: AppSettings = AppSettings()
    
    private let entriesKey = "caffeine_entries"
    private let settingsKey = "caffeine_settings"
    
    init() {
        load()
        if entries.isEmpty {
            seedSampleData()
        }
    }
    
    // MARK: - Computed Properties
    
    var todayEntries: [CaffeineEntry] {
        entries.filter { Calendar.current.isDateInToday($0.timestamp) }
              .sorted { $0.timestamp > $1.timestamp }
    }
    
    var todayTotal: Double {
        todayEntries.reduce(0) { $0 + $1.caffeineAmount }
    }
    
    var dailyLimitProgress: Double {
        min(todayTotal / settings.dailyLimit, 1.0)
    }
    
    var currentCaffeineLevel: Double {
        // Calculate remaining caffeine using half-life model
        let now = Date()
        return entries.reduce(0.0) { total, entry in
            let hoursElapsed = now.timeIntervalSince(entry.timestamp) / 3600
            let remaining = entry.caffeineAmount * pow(0.5, hoursElapsed / settings.halfLifeHours)
            return total + remaining
        }
    }
    
    var lastEntryTime: String? {
        guard let last = todayEntries.first else { return nil }
        return last.timeString
    }
    
    var statusColor: Color {
        let pct = dailyLimitProgress
        if pct < 0.5 { return Color(hex: "22C55E") }
        if pct < 0.75 { return Color(hex: "F59E0B") }
        return Color(hex: "EF4444")
    }
    
    var statusLabel: String {
        let pct = dailyLimitProgress
        if pct < 0.5 { return "On Track" }
        if pct < 0.75 { return "Moderate" }
        if pct < 1.0 { return "High" }
        return "Over Limit"
    }
    
    // MARK: - Weekly Data
    
    func weeklyData() -> [(day: String, amount: Double)] {
        let calendar = Calendar.current
        let today = Date()
        return (0..<7).reversed().map { offset in
            let date = calendar.date(byAdding: .day, value: -offset, to: today)!
            let dayEntries = entries.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
            let total = dayEntries.reduce(0) { $0 + $1.caffeineAmount }
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            return (day: formatter.string(from: date), amount: total)
        }
    }
    
    func entries(for date: Date) -> [CaffeineEntry] {
        entries.filter { Calendar.current.isDate($0.timestamp, inSameDayAs: date) }
               .sorted { $0.timestamp > $1.timestamp }
    }
    
    func totalCaffeine(for date: Date) -> Double {
        entries(for: date).reduce(0) { $0 + $1.caffeineAmount }
    }
    
    // MARK: - Actions
    
    func addEntry(_ entry: CaffeineEntry) {
        entries.append(entry)
        save()
    }
    
    func deleteEntry(_ entry: CaffeineEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }
    
    func deleteEntries(at offsets: IndexSet, from dayEntries: [CaffeineEntry]) {
        let idsToDelete = offsets.map { dayEntries[$0].id }
        entries.removeAll { idsToDelete.contains($0.id) }
        save()
    }
    
    // MARK: - Persistence
    
    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: entriesKey)
        }
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: entriesKey),
           let decoded = try? JSONDecoder().decode([CaffeineEntry].self, from: data) {
            entries = decoded
        }
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            settings = decoded
        }
    }
    
    func saveSettings() {
        save()
    }
    
    // MARK: - Sample Data
    
    private func seedSampleData() {
        let calendar = Calendar.current
        let now = Date()
        
        let sampleData: [(String, DrinkType, Double, Int, Int)] = [
            // today
            ("Espresso", .espresso, 63, 0, -8 * 3600),
            ("Drip Coffee", .coffee, 95, 0, -5 * 3600),
            ("Green Tea", .tea, 28, 0, -2 * 3600),
            // yesterday
            ("Latte", .coffee, 128, -1, -9 * 3600),
            ("Cold Brew", .coffee, 155, -1, -4 * 3600),
            // 2 days ago
            ("Espresso", .espresso, 63, -2, -8 * 3600),
            ("Black Tea", .tea, 47, -2, -5 * 3600),
            ("Red Bull", .energyDrink, 80, -2, -1 * 3600),
            // 3 days ago
            ("Drip Coffee", .coffee, 95, -3, -7 * 3600),
            ("Monster", .energyDrink, 160, -3, -3 * 3600),
            // 4 days ago
            ("Cappuccino", .espresso, 63, -4, -8 * 3600),
            ("Green Tea", .tea, 28, -4, -4 * 3600),
            // 5 days ago
            ("Cold Brew", .coffee, 155, -5, -9 * 3600),
            ("Diet Coke", .soda, 46, -5, -3 * 3600),
            // 6 days ago
            ("Espresso", .espresso, 126, -6, -8 * 3600),
        ]
        
        entries = sampleData.map { (name, type, caffeine, dayOffset, secondsOffset) in
            var date = calendar.date(byAdding: .day, value: dayOffset, to: now)!
            date = date.addingTimeInterval(TimeInterval(secondsOffset))
            return CaffeineEntry(
                drinkName: name,
                drinkType: type,
                caffeineAmount: caffeine,
                servingSize: 240,
                timestamp: date
            )
        }
        save()
    }
}
