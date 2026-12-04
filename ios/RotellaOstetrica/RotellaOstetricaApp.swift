import SwiftUI

@main
struct RotellaOstetricaApp: App {
    @State private var store = PregnancyStore()
    @State private var ads = AdsManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(ads)
                .task { await ads.start() }
        }
    }
}
