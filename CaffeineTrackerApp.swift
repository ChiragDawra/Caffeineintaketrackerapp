import SwiftUI

@main
struct CaffeineTrackerApp: App {
    @StateObject private var store = CaffeineStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
