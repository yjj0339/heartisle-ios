import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: IslandStore

    var body: some View {
        Group {
            switch store.status {
            case .recoveryNeeded:
                NavigationStack {
                    RecoveryView(embedded: false)
                }
            case .ready:
                readyContent
            }
        }
    }

    @ViewBuilder
    private var readyContent: some View {
        if let screen = LaunchConfig.demoScreen {
            DemoRoot(screen: screen)
        } else if store.state.settings.onboarded {
            RootTabs()
        } else {
            OnboardingView()
        }
    }
}

struct DemoRoot: View {
    @EnvironmentObject private var store: IslandStore
    let screen: DemoScreen

    var body: some View {
        switch screen {
        case .onboarding:
            OnboardingView(forcePreview: true)
        case .recovery:
            NavigationStack {
                RecoveryView(embedded: true)
            }
        case .entry:
            if let entry = store.state.entries.max(by: { $0.note.count < $1.note.count }) {
                EntryDetailView(entryID: entry.id)
            } else {
                RootTabs()
            }
        case .breathe:
            BreatheView()
        case .sharecard:
            ShareCardView()
        case .island:
            IslandDetailView()
        case .islandnight:
            IslandNightPreview()
        case .backfill:
            RetroComposeView(day: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date())
        case .today:
            RootTabs(initialTab: 0)
        case .ocean:
            RootTabs(initialTab: 1)
        case .insights:
            RootTabs(initialTab: 2)
        case .review:
            RootTabs(initialTab: 3)
        case .settings:
            RootTabs(initialTab: 4)
        }
    }
}

struct RootTabs: View {
    @State private var selection: Int

    init(initialTab: Int = 0) {
        _selection = State(initialValue: initialTab)
    }

    var body: some View {
        TabView(selection: $selection) {
            TodayView()
                .tabItem { Label("今日", systemImage: "sun.max.fill") }
                .tag(0)
            OceanView()
                .tabItem { Label("屿海", systemImage: "water.waves") }
                .tag(1)
            InsightsView()
                .tabItem { Label("洞察", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(2)
            ReviewView()
                .tabItem { Label("回顾", systemImage: "list.bullet.rectangle") }
                .tag(3)
            SettingsView()
                .tabItem { Label("我的", systemImage: "person.crop.circle") }
                .tag(4)
        }
        .tint(Theme.mint)
    }
}
