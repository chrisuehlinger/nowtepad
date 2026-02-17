import SwiftUI

@main
struct NowtepadApp: App {
    @StateObject private var store = NowtepadStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
