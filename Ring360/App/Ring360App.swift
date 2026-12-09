import SwiftUI

@main
struct Ring360App: App {
    @StateObject private var ring = RingManager()
    @StateObject private var health = HealthStore()
    @StateObject private var data = RingDataStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(ring)
                .environmentObject(health)
                .environmentObject(data)
                .preferredColorScheme(.dark)
        }
    }
}
