import Foundation

enum CompanionExpression: String {
    case happy, calm, sleepy, low, uneasy, spark
}

enum Companion {
    static let name = "小屿"

    static func expression(entries: [MoodEntry]) -> CompanionExpression {
        let cal = Calendar.current
        guard let cutoff = cal.date(byAdding: .day, value: -3, to: Date()) else { return .calm }
        guard let last = entries.filter({ $0.createdAt >= cutoff })
            .max(by: { $0.createdAt < $1.createdAt }) else { return .calm }
        switch last.mood {
        case .joy: return .happy
        case .energy: return .spark
        case .calm: return .calm
        case .tired: return .sleepy
        case .low: return .low
        case .anxious: return .uneasy
        }
    }

    static func lines(entries: [MoodEntry], stats: MoodStats, island: IslandState) -> [String] {
        let cal = Calendar.current
        let hour = cal.component(.hour, from: Date())
        let todayEntries = entries.filter { cal.isDateInToday($0.createdAt) }
        var out: [String] = []

        if hour < 5 {
            out.append("这么晚还没睡，我把岛上的风都调轻了。")
        } else if hour < 9 {
            out.append("早。海面上的光刚醒，你要不要也慢慢来。")
        } else if hour < 18 {
            out.append("我在岛上等了你一会儿，不着急。")
        } else {
            out.append("天要黑了，我把灯给你点上。")
        }

        if todayEntries.isEmpty {
            out.append("今天还没听到你的声音，位置我一直留着。")
        } else {
            out.append("今天你来了 \(todayEntries.count) 次，我都记着。")
            if let note = todayEntries.first?.note, !note.isEmpty {
                out.append("「\(String(note.prefix(14)))」——这句我替你收在岛上了。")
            }
        }

        if stats.streak >= 2 {
            out.append("连续 \(stats.streak) 天了。你不用夸自己，我替你记着。")
        }

        switch island.expression {
        case .low: out.append("难过的时候不用解释，坐下来就好。")
        case .uneasy: out.append("心里悬着的那件事，写下来会轻一点。要不要试试？")
        case .sleepy: out.append("累就先歇着，岛不会跑。")
        case .happy, .spark: out.append("你今天的光有点亮，我都眯眼了。")
        case .calm: out.append("这样平平静静的，其实也很好。")
        }

        if let obs = PatternEngine.observations(entries).first {
            out.append("我发现了件事：\(obs.title)")
        }

        out.append("岛上现在有 \(island.treeCount) 棵树，都是你种的。")
        if island.hasLighthouse {
            out.append("灯塔亮着——因为你连续来过 7 天以上。")
        }
        if island.hasBoat {
            out.append("海边那条小船，是你升到 3 级的时候漂来的。")
        }
        out.append("想听别的，就再点我一下。")
        return out
    }
}