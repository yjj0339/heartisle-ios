import Foundation

struct MoodCount: Identifiable {
    let mood: Mood
    let count: Int

    var id: String { mood.rawValue }
}

struct TrendPoint: Identifiable {
    let date: Date
    let score: Double

    var id: Date { date }
}

struct TagCount: Identifiable {
    let tag: String
    let count: Int

    var id: String { tag }
}

struct DaySummary: Identifiable {
    let date: Date
    let dominantMood: Mood
    let averageScore: Double
    let entryCount: Int

    var id: Date { date }
}

struct MoodStats {
    let entries: [MoodEntry]

    var totalCount: Int { entries.count }

    var recordedDays: Int {
        Set(entries.map(\.dayKey)).count
    }

    var daySummaries: [DaySummary] {
        let groups = Dictionary(grouping: entries) { $0.dayKey }
        return groups.values.compactMap { list -> DaySummary? in
            guard let first = list.first else { return nil }
            let weightSum = list.reduce(0.0) { $0 + Double($1.intensity) / 5.0 }
            let scoreSum = list.reduce(0.0) { $0 + $1.mood.score * Double($1.intensity) / 5.0 }
            let avg = weightSum > 0 ? scoreSum / weightSum : 0
            let dayStart = Calendar.current.startOfDay(for: list.map(\.createdAt).min() ?? first.createdAt)
            return DaySummary(date: dayStart,
                              dominantMood: MoodStats.dominantMood(of: list),
                              averageScore: avg,
                              entryCount: list.count)
        }
        .sorted { $0.date < $1.date }
    }

    var streak: Int {
        let days = Set(entries.map(\.dayKey))
        let cal = Calendar.current
        let f = MoodEntry.dayFormatter
        var cursor = cal.startOfDay(for: Date())
        if !days.contains(f.string(from: cursor)) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: cursor) else { return 0 }
            cursor = yesterday
            if !days.contains(f.string(from: cursor)) { return 0 }
        }
        var count = 0
        while days.contains(f.string(from: cursor)) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return count
    }

    var longestStreak: Int {
        let cal = Calendar.current
        let f = MoodEntry.dayFormatter
        let dates = Set(entries.map { f.string(from: cal.startOfDay(for: $0.createdAt)) })
            .compactMap { f.date(from: $0) }
            .sorted()
        var best = 0
        var run = 0
        var previous: Date?
        for date in dates {
            if let p = previous,
               let next = cal.date(byAdding: .day, value: 1, to: p),
               cal.isDate(next, inSameDayAs: date) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
            previous = date
        }
        return best
    }

    var distribution: [MoodCount] {
        var counts: [Mood: Int] = [:]
        for entry in entries {
            counts[entry.mood, default: 0] += 1
        }
        return counts.map { MoodCount(mood: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    var trend: [TrendPoint] {
        let cal = Calendar.current
        guard let cutoff = cal.date(byAdding: .day, value: -13, to: cal.startOfDay(for: Date())) else { return [] }
        return daySummaries
            .filter { $0.date >= cutoff }
            .map { TrendPoint(date: $0.date, score: $0.averageScore) }
    }

    var topTags: [TagCount] {
        var counts: [String: Int] = [:]
        for entry in entries {
            for tag in entry.tags {
                counts[tag, default: 0] += 1
            }
        }
        return counts.map { TagCount(tag: $0.key, count: $0.value) }
            .sorted { a, b in
                if a.count != b.count { return a.count > b.count }
                return a.tag < b.tag
            }
            .prefix(8)
            .map { $0 }
    }

    var averageScore: Double {
        guard !entries.isEmpty else { return 0 }
        let total = entries.reduce(0.0) { $0 + $1.mood.score }
        return total / Double(entries.count)
    }

    var averageIntensity: Double {
        guard !entries.isEmpty else { return 0 }
        let total = entries.reduce(0.0) { $0 + Double($1.intensity) }
        return total / Double(entries.count)
    }

    var weekInsight: String {
        let cal = Calendar.current
        guard let cutoff = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: Date())) else {
            return "去把今天的心情放上小岛吧。"
        }
        let recent = entries.filter { $0.createdAt >= cutoff }
        if recent.isEmpty {
            if entries.isEmpty {
                return "小岛还很安静。去「今日」写下一笔，这里就会慢慢亮起来。"
            }
            return "这一周还没有新的记录，屿海的灯一直为你留着。"
        }
        let dominant = MoodStats.dominantMood(of: recent)
        var sentence = "最近一周，你记下了 \(recent.count) 次心情，「\(dominant.label)」出现得最多。"
        if streak >= 2 {
            sentence += "连续 \(streak) 天的记录，让这座小岛越来越亮了。"
        } else {
            sentence += "有空的时候回来坐坐，岛上的潮汐会替你记得。"
        }
        return sentence
    }

    var aiSummaryText: String {
        let dominant = distribution.first?.mood.label ?? "还没有明显集中"
        let days = recordedDays
        let avg = String(format: "%.1f", averageScore)
        return """
        这是一个人最近的心情手账汇总（只有统计，没有原文）：
        记录总数：\(totalCount) 条；覆盖天数：\(days) 天；连续记录：\(streak) 天。
        最常出现的情绪：\(dominant)；平均情绪温度：\(avg)/5。
        """
    }

    func dominantMood(in interval: TimeInterval) -> Mood? {
        let cutoff = Date().addingTimeInterval(-interval)
        let recent = entries.filter { $0.createdAt >= cutoff }
        guard !recent.isEmpty else { return nil }
        return MoodStats.dominantMood(of: recent)
    }

    static func dominantMood(of list: [MoodEntry]) -> Mood {
        var counts: [Mood: Int] = [:]
        for entry in list {
            counts[entry.mood, default: 0] += 1
        }
        let best = counts.max { a, b in
            if a.value != b.value { return a.value < b.value }
            return a.key.score < b.key.score
        }
        return best?.key ?? .calm
    }
}
