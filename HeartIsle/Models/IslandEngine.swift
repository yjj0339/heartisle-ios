import Foundation

enum DayPhase: String {
    case dawn, day, dusk, night

    var label: String {
        switch self {
        case .dawn: return "清晨"
        case .day: return "白天"
        case .dusk: return "黄昏"
        case .night: return "夜里"
        }
    }
}

struct IslandState {
    let level: Int
    let xp: Int
    let xpProgress: Double
    let treeCount: Int
    let lanternCount: Int
    let hasLighthouse: Bool
    let hasBoat: Bool
    let starCount: Int
    let auroraIntensity: Double
    let weather: IslandWeather
    let expression: CompanionExpression
    let phase: DayPhase

    enum IslandWeather: String {
        case sunny, cloudy, drizzle, starryNight

        var label: String {
            switch self {
            case .sunny: return "晴"
            case .cloudy: return "多云"
            case .drizzle: return "小雨"
            case .starryNight: return "星夜"
            }
        }

        var symbol: String {
            switch self {
            case .sunny: return "sun.max.fill"
            case .cloudy: return "cloud.fill"
            case .drizzle: return "cloud.drizzle.fill"
            case .starryNight: return "sparkles"
            }
        }
    }

    static func compute(entries: [MoodEntry], stats: MoodStats, hourOverride: Int? = nil) -> IslandState {
        let breatheCount = entries.filter { $0.tags.contains("正念") }.count
        let xp = entries.count * 10 + stats.longestStreak * 5 + breatheCount * 5
        let level = max(1, Int(sqrt(Double(xp) / 60.0)) + 1)
        let threshold = 60.0 * Double((level - 1) * (level - 1))
        let nextThreshold = 60.0 * Double(level * level)
        let progress = (Double(xp) - threshold) / (nextThreshold - threshold)

        let treeCount = min(2 + level, 10)
        let lanternCount = min(stats.streak, 6)
        let hasLighthouse = stats.longestStreak >= 7
        let hasBoat = level >= 3
        let starCount = level >= 4 ? min(level - 3, 5) : 0
        let distinctMoods = Set(entries.map(\.mood)).count
        let auroraIntensity = min(Double(distinctMoods) / 6.0, 1.0)

        let cal = Calendar.current
        let cutoff = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: Date())) ?? Date()
        let recent = entries.filter { $0.createdAt >= cutoff }
        let avg: Double = recent.isEmpty ? 2.5 : recent.reduce(0.0) { $0 + $1.mood.score } / Double(recent.count)
        let weather: IslandWeather
        if avg >= 3.5 { weather = .sunny }
        else if avg >= 2.5 { weather = .cloudy }
        else if avg >= 1.5 { weather = .drizzle }
        else { weather = .starryNight }

        let hour = hourOverride ?? cal.component(.hour, from: Date())
        let phase: DayPhase
        if hour >= 5 && hour < 8 { phase = .dawn }
        else if hour >= 8 && hour < 17 { phase = .day }
        else if hour >= 17 && hour < 20 { phase = .dusk }
        else { phase = .night }

        return IslandState(level: level,
                           xp: xp,
                           xpProgress: progress.clamped(to: 0...1),
                           treeCount: treeCount,
                           lanternCount: lanternCount,
                           hasLighthouse: hasLighthouse,
                           hasBoat: hasBoat,
                           starCount: starCount,
                           auroraIntensity: auroraIntensity,
                           weather: weather,
                           expression: Companion.expression(entries: entries),
                           phase: phase)
    }
}

extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}