import SwiftUI

@main
struct CaffeineTrackerApp: App {
    @StateObject private var store = CaffeineStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .onAppear {
                    // Ask for notification permission right away.
                    // We do this on appear so it fires after the splash screen
                    // has had a moment to display — feels less intrusive.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                        NotificationManager.shared.requestPermission { granted in
                            guard granted else { return }
                            // Schedule the recurring ones now that we have permission
                            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
                            NotificationManager.shared.scheduleAll(
                                settings: store.settings,
                                yesterdayMg: store.totalCaffeine(for: yesterday)
                            )
                        }
                    }
                }
        }
    }
}
