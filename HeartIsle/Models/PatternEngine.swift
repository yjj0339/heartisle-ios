import Foundation

struct Observation: Identifiable {
    let id: String
    let icon: String
    let title: String
    let text: String
}

enum PatternEngine {
    static func observations(_ entries: [MoodEntry]) -> [Observation] {
        guard entries.count >= 7 else {
            let needed = max(7 - entries.count, 1)
            return [Observation(id: "warmup",
                                icon: "hourglass",
                                title: "再记 \(needed) 天就可以了",
                                text: "心屿需要一点时间来认识你。")]
        }
        var scored: [(Observation, Double)] = []
        let cal = Calendar.current

        // Weekday pattern
        var weekdayScores: [Int: [Double]] = [:]
        for e in entries {
            let wd = cal.component(.weekday, from: e.createdAt)
            weekdayScores[wd, default: []].append(e.mood.score)
        }
        let qualified = weekdayScores.filter { $0.value.count >= 2 }
        if qualified.count >= 3,
           let best = qualified.max(by: { avg($0.value) < avg($1.value) }),
           let worst = qualified.min(by: { avg($0.value) < avg($1.value) }) {
            let diff = avg(best.value) - avg(worst.value)
            if diff >= 0.5 {
                let names = ["", "周日", "周一", "周二", "周三", "周四", "周五", "周六"]
                scored.append((Observation(id: "weekday",
                                           icon: "calendar",
                                           title: "你的\(names[best.key])最亮",
                                           text: "平均心情温度比\(names[worst.key])高 \(String(format: "%.1f", diff))"), diff))
            }
        }

        // Time of day pattern
        let dayparts: [(id: String, start: Int, end: Int, label: String, emoji: String)] = [
            ("morning", 5, 11, "清晨", "☀️"),
            ("afternoon", 11, 18, "午后", "🌤"),
            ("evening", 18, 23, "夜晚", "🌙"),
            ("night", 23, 5, "深夜", "🌌"),
        ]
        var dpScores: [(label: String, avg: Double, count: Int, emoji: String)] = []
        for dp in dayparts {
            let filtered = entries.filter { e in
                let h = cal.component(.hour, from: e.createdAt)
                if dp.start < dp.end { return h >= dp.start && h < dp.end }
                return h >= dp.start || h < dp.end
            }
            if filtered.count >= 3 {
                let a = avg(filtered.map(\.mood.score))
                dpScores.append((dp.label, a, filtered.count, dp.emoji))
            }
        }
        if dpScores.count >= 2 {
            let sorted = dpScores.sorted { $0.avg > $1.avg }
            let diff = sorted[0].avg - sorted[sorted.count - 1].avg
            if diff >= 0.6 {
                scored.append((Observation(id: "daypart",
                                           icon: "clock",
                                           title: "\(sorted[0].emoji) \(sorted[0].label)的你更明亮",
                                           text: "心情温度最高，比\(sorted[sorted.count - 1].label)高 \(String(format: "%.1f", diff))"), diff))
            }
        }

        // Tag uplift
        let overallAvg = avg(entries.map(\.mood.score))
        var tagScores: [String: [Double]] = [:]
        for e in entries {
            for tag in e.tags {
                tagScores[tag, default: []].append(e.mood.score)
            }
        }
        var tagObservations: [(Observation, Double)] = []
        for (tag, scores) in tagScores where scores.count >= 3 {
            let tagAvg = avg(scores)
            let diff = tagAvg - overallAvg
            if abs(diff) >= 0.5 {
                let dir = diff > 0 ? "高" : "低"
                tagObservations.append((Observation(id: "tag_\(tag)",
                                                    icon: "tag",
                                                    title: "「\(tag)」陪你的时候",
                                                    text: "心情温度平均比全部记录\(dir) \(String(format: "%.1f", abs(diff)))"), abs(diff)))
            }
        }
        let topTags = tagObservations.sorted {
            if $0.1 != $1.1 { return $0.1 > $1.1 }
            return $0.0.id < $1.0.id
        }
        scored.append(contentsOf: topTags.prefix(2))

        // Week trend
        let today = cal.startOfDay(for: Date())
        if let lastWeek = cal.date(byAdding: .day, value: -7, to: today),
           let prevWeek = cal.date(byAdding: .day, value: -14, to: today) {
            let recent = entries.filter { $0.createdAt >= lastWeek && $0.createdAt < today }
            let previous = entries.filter { $0.createdAt >= prevWeek && $0.createdAt < lastWeek }
            if recent.count >= 3 && previous.count >= 3 {
                let rAvg = avg(recent.map(\.mood.score))
                let pAvg = avg(previous.map(\.mood.score))
                let diff = rAvg - pAvg
                if abs(diff) >= 0.4 {
                    let title = diff > 0 ? "这一周比上周更亮了" : "这一周比上周沉了些"
                    let body = diff > 0
                        ? "心情温度上升了 \(String(format: "%.1f", diff))"
                        : "心情温度下降了 \(String(format: "%.1f", abs(diff)))，记得给自己一些温柔"
                    scored.append((Observation(id: "trend",
                                               icon: "chart.line.uptrend.xyaxis",
                                               title: title,
                                               text: body), abs(diff)))
                }
            }
        }

        scored.sort { $0.1 > $1.1 }
        let tops = Array(scored.prefix(4))
        if tops.isEmpty {
            return [Observation(id: "subtle",
                                icon: "sparkles",
                                title: "还在慢慢认识你",
                                text: "数据越多，心屿的观察越清晰。")]
        }
        return tops.map(\.0)
    }

    private static func avg(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        return values.reduce(0.0, +) / Double(values.count)
    }
}