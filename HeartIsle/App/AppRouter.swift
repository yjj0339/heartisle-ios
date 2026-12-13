import Foundation

enum DemoScreen: String {
    case today
    case ocean
    case insights
    case review
    case settings
    case recovery
    case onboarding
    case entry
    case breathe
    case sharecard
    case island
    case islandnight
    case backfill
}

enum LaunchConfig {
    static let isDemo: Bool = CommandLine.arguments.contains("-uiDemo")

    static let demoScreen: DemoScreen? = {
        let args = CommandLine.arguments
        guard let index = args.firstIndex(of: "-screen"), index + 1 < args.count else { return nil }
        return DemoScreen(rawValue: args[index + 1])
    }()
}
