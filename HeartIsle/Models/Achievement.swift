import Foundation

struct Achievement: Identifiable {
    let id: String
    let symbol: String
    let title: String
    let desc: String

    static let all: [Achievement] = [
        Achievement(id: "first_light", symbol: "lamp.desk.fill", title: "第一盏灯", desc: "记下第一条心情"),
        Achievement(id: "seven_nights", symbol: "moon.stars.fill", title: "七夜连星", desc: "连续记录 7 天"),
        Achievement(id: "thirty_days", symbol: "calendar.badge.checkmark", title: "三十日屿", desc: "连续记录 30 天"),
        Achievement(id: "hundred_waves", symbol: "water.waves", title: "百星之海", desc: "累积 100 条记录"),
        Achievement(id: "six_colors", symbol: "rainbow", title: "六色极光", desc: "体验过全部 6 种心情"),
        Achievement(id: "night_sailor", symbol: "moon.zzz.fill", title: "夜航员", desc: "在晚上 10 点后记录了 5 次"),
        Achievement(id: "early_bird", symbol: "sunrise.fill", title: "早起鸟", desc: "在早上 8 点前记录了 5 次"),
        Achievement(id: "breather", symbol: "wind", title: "呼吸者", desc: "完成了 3 次呼吸练习"),
        Achievement(id: "collector", symbol: "tag.fill", title: "标签收藏家", desc: "用过 8 种不同的标签"),
        Achievement(id: "full_moon", symbol: "moon.circle.fill", title: "满月回顾", desc: "单月记录了 20 条以上"),
        Achievement(id: "echo_walker", symbol: "figure.walk", title: "回声旅人", desc: "记录跨度超过 60 天"),
        Achievement(id: "isle_lord", symbol: "crown.fill", title: "岛主", desc: "小岛达到 5 级"),
    ]

    static func computeUnlocked(entries: [MoodEntry], stats: MoodStats, island: IslandState) -> [Achievement] {
        var unlocked: [Achievement] = []
        let cal = Calendar.current
        for a in all {
            let match: Bool
            switch a.id {
            case "first_light": match = entries.count >= 1
            case "seven_nights": match = stats.longestStreak >= 7
            case "thirty_days": match = stats.longestStreak >= 30
            case "hundred_waves": match = entries.count >= 100
            case "six_colors": match = Set(entries.map(\.mood)).count == 6
            case "night_sailor": match = entries.filter({ cal.component(.hour, from: $0.createdAt) >= 22 }).count >= 5
            case "early_bird": match = entries.filter({ let h = cal.component(.hour, from: $0.createdAt); return h >= 6 && h < 8 }).count >= 5
            case "breather": match = entries.filter({ $0.tags.contains("正念") }).count >= 3
            case "collector": match = Set(entries.flatMap(\.tags)).count >= 8
            case "full_moon":
                if let interval = cal.dateInterval(of: .month, for: Date()) {
                    match = entries.filter({ interval.contains($0.createdAt) }).count >= 20
                } else { match = false }
            case "echo_walker":
                if let first = entries.map(\.createdAt).min(),
                   let days = cal.dateComponents([.day], from: first, to: Date()).day {
                    match = days >= 60
                } else { match = false }
            case "isle_lord": match = island.level >= 5
            default: match = false
            }
            if match { unlocked.append(a) }
        }
        return unlocked
    }
}