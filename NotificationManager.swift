import Foundation
import UserNotifications

// Handles all notification scheduling in one place.
// Call `requestPermission()` on app launch, then `scheduleAll()` whenever settings change.

class NotificationManager: @unchecked Sendable {
    static let shared = NotificationManager()
    private init() {}

    // Whether we've already fired a 75%/90% alert today (persisted across launches)
    private var firedAlerts: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "fired_limit_alerts") ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "fired_limit_alerts") }
    }

    // ─────────────────────────────────────────────
    // MARK: - Permission
    // ─────────────────────────────────────────────

    func requestPermission(completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                completion?(granted)
            }
        }
    }

    // ─────────────────────────────────────────────
    // MARK: - Schedule Everything
    // ─────────────────────────────────────────────

    func scheduleAll(settings: AppSettings, yesterdayMg: Double = 0) {
        // clear old ones first so we don't double-up
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [
            "morning_briefing",
            "hydration_10am", "hydration_1pm", "hydration_4pm",
            "sleep_cutoff_warning"
        ])

        guard settings.notificationsEnabled else { return }

        if settings.morningBriefing {
            scheduleMorningBriefing(yesterdayMg: yesterdayMg)
        }
        if settings.hydrationReminders {
            scheduleHydrationReminders()
        }
        scheduleSleepCutoffWarning(cutoffHour: settings.sleepCutoffHour)
    }

    // ─────────────────────────────────────────────
    // MARK: - Morning Briefing  (8:00 AM daily)
    // ─────────────────────────────────────────────

    private func scheduleMorningBriefing(yesterdayMg: Double) {
        let content = UNMutableNotificationContent()
        content.title = "☀️ Good morning!"

        if yesterdayMg > 0 {
            content.body = "You had \(Int(yesterdayMg)) mg yesterday. Today's a fresh start — make it a good one."
        } else {
            content.body = "Start tracking your caffeine today to stay sharp and sleep well tonight."
        }
        content.sound = .default

        var comps = DateComponents()
        comps.hour = 8
        comps.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: "morning_briefing", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    // ─────────────────────────────────────────────
    // MARK: - Hydration Reminders
    // ─────────────────────────────────────────────

    // Caffeine is a mild diuretic, so we nudge the user to drink water
    // three times a day — morning, after lunch, and mid-afternoon.

    private func scheduleHydrationReminders() {
        let reminders: [(hour: Int, id: String, message: String)] = [
            (10, "hydration_10am", "💧 Caffeine dehydrates — time for a glass of water to keep things balanced."),
            (13, "hydration_1pm",  "💧 Post-lunch hydration check. Water helps caffeine work better, not harder."),
            (16, "hydration_4pm",  "💧 Afternoon slump? Drink water before reaching for another coffee."),
        ]

        for reminder in reminders {
            let content = UNMutableNotificationContent()
            content.title = "Hydration Reminder"
            content.body  = reminder.message
            content.sound = .default

            var comps = DateComponents()
            comps.hour   = reminder.hour
            comps.minute = 0

            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let req = UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(req)
        }
    }

    // ─────────────────────────────────────────────
    // MARK: - Sleep Window Warning
    // ─────────────────────────────────────────────

    // Fires 1 hour before the user's chosen sleep cutoff as a heads-up
    // to stop drinking caffeine. Only scheduled once per day.

    private func scheduleSleepCutoffWarning(cutoffHour: Int) {
        let content = UNMutableNotificationContent()
        content.title = "🌙 Sleep window approaching"
        content.body  = "Your caffeine cutoff is in an hour. Any more now could affect your sleep quality tonight."
        content.sound = .default

        var comps = DateComponents()
        comps.hour   = max(0, cutoffHour - 1)
        comps.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: "sleep_cutoff_warning", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    // ─────────────────────────────────────────────
    // MARK: - Limit Alert (fired immediately when threshold crossed)
    // ─────────────────────────────────────────────

    // Called from CaffeineStore.addEntry() each time a drink is logged.
    // Only fires once per threshold per day to avoid repeating alerts.

    func checkAndFireLimitAlert(current: Double, limit: Double) {
        let pct = current / limit
        let today = formattedToday()

        let alertID: String
        let alertBody: String
        var alerts = firedAlerts

        if pct >= 0.9 && !alerts.contains("90pct_\(today)") {
            alertID   = "limit_90pct_\(today)"
            alertBody = "You've used 90% of your daily limit (\(Int(current)) / \(Int(limit)) mg). Consider stopping here."
            alerts.insert("90pct_\(today)")
            firedAlerts = alerts
        } else if pct >= 0.75 && !alerts.contains("75pct_\(today)") {
            alertID   = "limit_75pct_\(today)"
            alertBody = "You're at 75% of your daily limit (\(Int(current)) / \(Int(limit)) mg). Take it easy from here."
            alerts.insert("75pct_\(today)")
            firedAlerts = alerts
        } else {
            return // nothing to fire
        }

        let content = UNMutableNotificationContent()
        content.title = "⚠️ Caffeine Limit Alert"
        content.body  = alertBody
        content.sound = .default

        // nil trigger = fire immediately
        let req = UNNotificationRequest(identifier: alertID, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req)
    }

    // ─────────────────────────────────────────────
    // MARK: - Helpers
    // ─────────────────────────────────────────────

    private func formattedToday() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}
