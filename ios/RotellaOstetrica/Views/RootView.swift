import SwiftUI

enum AppTab: Hashable {
    case pregnancy, tools
}

struct RootView: View {
    @State private var selection: AppTab = {
        #if DEBUG
        // Screenshot automation: -screenshotTab tools
        if UserDefaults.standard.string(forKey: "screenshotTab") == "tools" { return .tools }
        #endif
        return .pregnancy
    }()

    var body: some View {
        // System TabView: the tab bar is Liquid Glass and floats above content.
        TabView(selection: $selection) {
            Tab("Gravidanza", systemImage: "heart.text.clipboard", value: .pregnancy) {
                PregnancyView()
                    .adBanner()
            }
            Tab("Calcoli", systemImage: "calendar.badge.clock", value: .tools) {
                ToolsView { selection = .pregnancy }
                    .adBanner()
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

#Preview {
    RootView()
        .environment(PregnancyStore(defaults: UserDefaults(suiteName: "preview")!))
        .environment(AdsManager())
}
