import Foundation
import SwiftUI
import Combine

class CaffeineStore: ObservableObject {
    @Published var entries:      [CaffeineEntry] = []
    @Published var settings:     AppSettings     = AppSettings()
    @Published var wellnessLogs: [WellnessLog]   = []

    private let entriesKey      = "caffeine_entries"
    private let hasLaunchedKey  = "has_launched_before"
    private let settingsKey = "caffeine_settings"
    private let wellnessKey = "wellness_logs"

    init() {
        load()
        // On first real launch, mark the app as launched.
        // No sample data is seeded — the user starts with a clean slate
        // and all their real entries persist correctly via UserDefaults.
        if !UserDefaults.standard.bool(forKey: hasLaunchedKey) {
            UserDefaults.standard.set(true, forKey: hasLaunchedKey)
        }
    }

    // MARK: - Basic Today Properties

    var todayEntries: [CaffeineEntry] {
        entries.filter { Calendar.current.isDateInToday($0.timestamp) }.sorted { $0.timestamp > $1.timestamp }
    }
    var todayTotal: Double { todayEntries.reduce(0) { $0 + $1.caffeineAmount } }
    var dailyLimitProgress: Double { min(todayTotal / settings.dailyLimit, 1.0) }
    var currentCaffeineLevel: Double { caffeineAtTime(Date()) }
    var lastEntryTime: String? { todayEntries.first?.timeString }

    var statusColor: Color {
        let p = dailyLimitProgress
        if p < 0.5 { return Color(hex: "22C55E") }
        if p < 0.75 { return Color(hex: "F59E0B") }
        return Color(hex: "EF4444")
    }
    var statusLabel: String {
        let p = dailyLimitProgress
        if p < 0.5 { return "On Track" }
        if p < 0.75 { return "Moderate" }
        if p < 1.0 { return "High" }
        return "Over Limit"
    }

    // MARK: - Decay Curve

    // How much caffeine is biologically active at any point in time
    func caffeineAtTime(_ time: Date) -> Double {
        entries.reduce(0.0) { total, entry in
            guard entry.timestamp <= time else { return total }
            let hours = time.timeIntervalSince(entry.timestamp) / 3600
            return total + entry.caffeineAmount * pow(0.5, hours / settings.halfLifeHours)
        }
    }

    // 96 sample points (every 15 min) across the full 24h day for charting
    func decayCurvePoints() -> [(hour: Double, mg: Double)] {
        let start = Calendar.current.startOfDay(for: Date())
        return stride(from: 0.0, through: 24.0, by: 0.25).map { hour in
            (hour: hour, mg: caffeineAtTime(start.addingTimeInterval(hour * 3600)))
        }
    }

    // When will active caffeine drop below the safe threshold?
    func sleepSafeTime(threshold: Double = 50) -> Date? {
        let now = Date()
        guard caffeineAtTime(now) >= threshold else { return nil }
        for minuteOffset in stride(from: 15, to: 24 * 60, by: 15) {
            let future = now.addingTimeInterval(TimeInterval(minuteOffset * 60))
            if caffeineAtTime(future) < threshold { return future }
        }
        return nil
    }

    // MARK: - Last Coffee Suggestion
    // Works backwards from sleep cutoff: time = halfLife x log2(mg / safeThreshold)
    func suggestedLastCoffeeTime(forDrinkMg mg: Double = 95) -> Date? {
        let safe = 50.0
        guard mg > safe else { return nil }
        let hoursToDecay = settings.halfLifeHours * log2(mg / safe)
        guard let bedtime = Calendar.current.date(bySettingHour: settings.sleepCutoffHour, minute: 0, second: 0, of: Date()) else { return nil }
        return bedtime.addingTimeInterval(-hoursToDecay * 3600)
    }

    // MARK: - Streaks

    var currentStreak: Int {
        let cal = Calendar.current
        var streak = 0
        var day = cal.startOfDay(for: Date())
        let todayAmt = totalCaffeine(for: day)
        if todayAmt > settings.dailyLimit { return 0 }
        if todayAmt > 0 { streak = 1 }
        // Check backward from yesterday — today may not have entries yet mid-day
        var checkDay = cal.date(byAdding: .day, value: -1, to: day)!
        while true {
            let amt = totalCaffeine(for: checkDay)
            if amt <= 0 || amt > settings.dailyLimit { break }
            streak += 1
            checkDay = cal.date(byAdding: .day, value: -1, to: checkDay)!
        }
        return streak
    }

    var bestStreak: Int {
        let cal = Calendar.current
        guard let earliest = entries.map({ $0.timestamp }).min() else { return 0 }
        var current = 0, best = 0
        var day = cal.startOfDay(for: earliest)
        let today = cal.startOfDay(for: Date())
        while day <= today {
            let amt = totalCaffeine(for: day)
            if amt > 0 && amt <= settings.dailyLimit { current += 1; best = max(best, current) }
            else if amt > settings.dailyLimit { current = 0 }
            day = cal.date(byAdding: .day, value: 1, to: day)!
        }
        return best
    }

    var totalLoggedDays: Int {
        let cal = Calendar.current
        return Set(entries.map { cal.startOfDay(for: $0.timestamp) }).count
    }

    // MARK: - Hour-of-Day Distribution
    func hourlyDistribution() -> [Int: Double] {
        var result: [Int: Double] = [:]
        for entry in entries {
            let h = Calendar.current.component(.hour, from: entry.timestamp)
            result[h, default: 0] += entry.caffeineAmount
        }
        return result
    }

    // MARK: - Drink Type Breakdown
    func drinkTypeBreakdown() -> [(type: DrinkType, total: Double, count: Int)] {
        var totals: [DrinkType: (Double, Int)] = [:]
        for entry in entries {
            let (mg, ct) = totals[entry.drinkType] ?? (0, 0)
            totals[entry.drinkType] = (mg + entry.caffeineAmount, ct + 1)
        }
        return totals.map { (type: $0.key, total: $0.value.0, count: $0.value.1) }.sorted { $0.total > $1.total }
    }

    // MARK: - Monthly Averages
    func monthlyAverage(for month: Date) -> Double {
        let cal = Calendar.current
        guard let range = cal.range(of: .day, in: .month, for: month),
              let first = cal.date(from: cal.dateComponents([.year, .month], from: month)) else { return 0 }
        var total = 0.0; var days = 0
        for d in range {
            guard let date = cal.date(byAdding: .day, value: d - 1, to: first), date <= Date() else { continue }
            let mg = totalCaffeine(for: date); if mg > 0 { total += mg; days += 1 }
        }
        return days > 0 ? total / Double(days) : 0
    }

    func overLimitDays(in month: Date) -> Int {
        let cal = Calendar.current
        guard let range = cal.range(of: .day, in: .month, for: month),
              let first = cal.date(from: cal.dateComponents([.year, .month], from: month)) else { return 0 }
        var count = 0
        for d in range {
            guard let date = cal.date(byAdding: .day, value: d - 1, to: first), date <= Date() else { continue }
            if totalCaffeine(for: date) > settings.dailyLimit { count += 1 }
        }
        return count
    }

    // MARK: - Weekly Data + Trend Line
    func weeklyData() -> [(day: String, amount: Double)] {
        let cal = Calendar.current; let today = Date()
        let fmt = DateFormatter(); fmt.dateFormat = "EEE"
        let offsets: [Int] = Array((0..<7).reversed())
        return offsets.map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: today)!
            let total: Double = entries
                .filter { cal.isDate($0.timestamp, inSameDayAs: date) }
                .reduce(0.0) { $0 + $1.caffeineAmount }
            return (day: fmt.string(from: date), amount: total)
        }
    }

    func weeklyMovingAverage() -> [Double] {
        let raw: [Double] = weeklyData().map { $0.amount }
        return raw.enumerated().map { (i, _) -> Double in
            let lo = max(0, i - 1)
            let hi = min(raw.count - 1, i + 1)
            let window: [Double] = (lo...hi).map { raw[$0] }.filter { $0 > 0 }
            return window.isEmpty ? 0.0 : window.reduce(0.0, +) / Double(window.count)
        }
    }

    // MARK: - Per-Date Helpers
    func entries(for date: Date) -> [CaffeineEntry] {
        entries.filter { Calendar.current.isDate($0.timestamp, inSameDayAs: date) }.sorted { $0.timestamp > $1.timestamp }
    }
    func totalCaffeine(for date: Date) -> Double {
        entries(for: date).reduce(0) { $0 + $1.caffeineAmount }
    }

    // MARK: - Wellness Logs
    func wellnessLog(for date: Date) -> WellnessLog? {
        wellnessLogs.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    func saveWellnessLog(_ log: WellnessLog) {
        if let idx = wellnessLogs.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: log.date) }) {
            wellnessLogs[idx] = log
        } else {
            wellnessLogs.append(log)
        }
        save()
    }

    // MARK: - Actions
    func addEntry(_ entry: CaffeineEntry) {
        entries.append(entry)
        save()
        NotificationManager.shared.checkAndFireLimitAlert(current: todayTotal, limit: settings.dailyLimit)
    }
    func deleteEntry(_ entry: CaffeineEntry) {
        entries.removeAll { $0.id == entry.id }; save()
    }
    func deleteEntries(at offsets: IndexSet, from dayEntries: [CaffeineEntry]) {
        let ids = offsets.map { dayEntries[$0].id }
        entries.removeAll { ids.contains($0.id) }; save()
    }

    // MARK: - Persistence
    private func save() {
        if let d = try? JSONEncoder().encode(entries)      { UserDefaults.standard.set(d, forKey: entriesKey) }
        if let d = try? JSONEncoder().encode(settings)     { UserDefaults.standard.set(d, forKey: settingsKey) }
        if let d = try? JSONEncoder().encode(wellnessLogs) { UserDefaults.standard.set(d, forKey: wellnessKey) }
    }
    private func load() {
        if let d = UserDefaults.standard.data(forKey: entriesKey),  let v = try? JSONDecoder().decode([CaffeineEntry].self, from: d) { entries = v }
        if let d = UserDefaults.standard.data(forKey: settingsKey), let v = try? JSONDecoder().decode(AppSettings.self,   from: d) { settings = v }
        if let d = UserDefaults.standard.data(forKey: wellnessKey), let v = try? JSONDecoder().decode([WellnessLog].self, from: d) { wellnessLogs = v }
    }
    func saveSettings() {
        save()
        if settings.notificationsEnabled {
            let yest = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
            NotificationManager.shared.scheduleAll(settings: settings, yesterdayMg: totalCaffeine(for: yest))
        }
    }

    private func seedSampleData() {
        let cal = Calendar.current
        let now = Date()

        struct SeedItem {
            let name: String
            let type: DrinkType
            let mg: Double
            let dayOffset: Int
            let secOffset: TimeInterval
        }

        let items: [SeedItem] = [
            SeedItem(name: "Espresso",    type: .espresso,    mg: 63,  dayOffset:  0, secOffset: -8*3600),
            SeedItem(name: "Drip Coffee", type: .coffee,      mg: 95,  dayOffset:  0, secOffset: -5*3600),
            SeedItem(name: "Green Tea",   type: .tea,         mg: 28,  dayOffset:  0, secOffset: -2*3600),
            SeedItem(name: "Latte",       type: .coffee,      mg: 128, dayOffset: -1, secOffset: -9*3600),
            SeedItem(name: "Cold Brew",   type: .coffee,      mg: 155, dayOffset: -1, secOffset: -4*3600),
            SeedItem(name: "Espresso",    type: .espresso,    mg: 63,  dayOffset: -2, secOffset: -8*3600),
            SeedItem(name: "Black Tea",   type: .tea,         mg: 47,  dayOffset: -2, secOffset: -5*3600),
            SeedItem(name: "Red Bull",    type: .energyDrink, mg: 80,  dayOffset: -2, secOffset: -1*3600),
            SeedItem(name: "Drip Coffee", type: .coffee,      mg: 95,  dayOffset: -3, secOffset: -7*3600),
            SeedItem(name: "Monster",     type: .energyDrink, mg: 160, dayOffset: -3, secOffset: -3*3600),
            SeedItem(name: "Cappuccino",  type: .espresso,    mg: 63,  dayOffset: -4, secOffset: -8*3600),
            SeedItem(name: "Green Tea",   type: .tea,         mg: 28,  dayOffset: -4, secOffset: -4*3600),
            SeedItem(name: "Cold Brew",   type: .coffee,      mg: 155, dayOffset: -5, secOffset: -9*3600),
            SeedItem(name: "Diet Coke",   type: .soda,        mg: 46,  dayOffset: -5, secOffset: -3*3600),
            SeedItem(name: "Espresso",    type: .espresso,    mg: 126, dayOffset: -6, secOffset: -8*3600),
        ]

        entries = items.map { item in
            var date = cal.date(byAdding: .day, value: item.dayOffset, to: now)!
            date = date.addingTimeInterval(item.secOffset)
            return CaffeineEntry(
                drinkName: item.name,
                drinkType: item.type,
                caffeineAmount: item.mg,
                servingSize: 240,
                timestamp: date
            )
        }

        let day1 = cal.date(byAdding: .day, value: -1, to: now)!
        let day2 = cal.date(byAdding: .day, value: -2, to: now)!
        let day3 = cal.date(byAdding: .day, value: -3, to: now)!
        let day4 = cal.date(byAdding: .day, value: -4, to: now)!
        let day5 = cal.date(byAdding: .day, value: -5, to: now)!

        wellnessLogs = [
            WellnessLog(date: day1, sleepQuality: 3, morningEnergy: 3, afternoonEnergy: 2),
            WellnessLog(date: day2, sleepQuality: 2, morningEnergy: 2, afternoonEnergy: 3, notes: "Felt tired after Monster late in day"),
            WellnessLog(date: day3, sleepQuality: 4, morningEnergy: 4, afternoonEnergy: 4),
            WellnessLog(date: day4, sleepQuality: 5, morningEnergy: 5, afternoonEnergy: 4),
            WellnessLog(date: day5, sleepQuality: 4, morningEnergy: 3, afternoonEnergy: 3),
        ]
        save()
    }
}
