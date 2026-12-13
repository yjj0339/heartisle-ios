import SwiftUI

@main
struct HeartIsleApp: App {
    @StateObject private var store: IslandStore

    init() {
        _store = StateObject(wrappedValue: IslandStore(demo: LaunchConfig.isDemo))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Theme.mint)
                .preferredColorScheme(.light)
                .environment(\.locale, Locale(identifier: "zh_Hans_CN"))
        }
    }
}
