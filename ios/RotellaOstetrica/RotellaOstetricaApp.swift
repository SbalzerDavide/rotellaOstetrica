import SwiftUI

@main
struct RotellaOstetricaApp: App {
    @State private var store = PregnancyStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
        }
    }
}
