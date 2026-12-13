import Foundation

enum DemoData {
    static func makeState(appVersion: String) -> AppState {
        var rng = SeededGenerator(seed: 20261213)
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var entries: [MoodEntry] = []
        var recentNotes: [Mood: String] = [:]

        for offset in stride(from: 109, through: 1, by: -1) {
            guard let day = cal.date(byAdding: .day, value: -offset, to: today) else { continue }
            let roll = Int.random(in: 0..<10, using: &rng)
            if roll < 3 { continue }
            let count = Int.random(in: 0..<10, using: &rng) < 3 ? 2 : 1
            for _ in 0..<count {
                let mood = pickMood(&rng)
                let hour = Int.random(in: 6...23, using: &rng)
                let minute = Int.random(in: 0...59, using: &rng)
                let date = cal.date(byAdding: .minute, value: hour * 60 + minute, to: day) ?? day
                entries.append(makeEntry(mood: mood, date: date, rng: &rng, recent: &recentNotes))
            }
        }

        // 正念 entries for breather achievement
        for (offset, hour) in [(45, 7), (30, 21), (15, 8)] {
            guard let day = cal.date(byAdding: .day, value: -offset, to: today) else { continue }
            let date = cal.date(byAdding: .minute, value: hour * 60 + 30, to: day) ?? day
            entries.append(MoodEntry(createdAt: date, mood: .calm, intensity: 4,
                                     note: "跟着呼吸练习走了一分钟，心慢慢稳下来了。", tags: ["正念"]))
        }

        let joyDate = cal.date(byAdding: .minute, value: 9 * 60 + 12, to: today) ?? today
        entries.append(MoodEntry(createdAt: joyDate, mood: .joy, intensity: 4,
                                 note: "早上看见窗外的光落在桌角，忽然觉得今天会不错。", tags: ["天气", "日常"]))
        let calmDate = cal.date(byAdding: .minute, value: 20 * 60 + 46, to: today) ?? today
        entries.append(MoodEntry(createdAt: calmDate, mood: .calm, intensity: 3,
                                 note: "把今天的事情一件件收好，关灯。", tags: ["夜晚", "独处"]))

        var state = AppState(lastSavedAppVersion: appVersion)
        state.profileName = "小满"
        state.entries = entries
        state.settings = Settings(onboarded: true, reminderEnabled: false, reminderHour: 21, reminderMinute: 0)
        state.lastBackupAt = Date().addingTimeInterval(-3 * 3600)
        return state
    }

    private static func pickMood(_ rng: inout SeededGenerator) -> Mood {
        let roll = Int.random(in: 0..<20, using: &rng)
        switch roll {
        case 0..<5: return .calm
        case 5..<9: return .joy
        case 9..<12: return .energy
        case 12..<15: return .tired
        case 15..<18: return .low
        default: return .anxious
        }
    }

    private static func makeEntry(mood: Mood, date: Date, rng: inout SeededGenerator, recent: inout [Mood: String]) -> MoodEntry {
        let pool = notes(for: mood)
        var note = pool[Int.random(in: 0..<pool.count, using: &rng)]
        if note == recent[mood], pool.count > 1, let index = pool.firstIndex(of: note) {
            note = pool[(index + 1) % pool.count]
        }
        recent[mood] = note
        let tagPool = tags(for: mood)
        var picked: [String] = []
        if let first = tagPool.randomElement(using: &rng) {
            picked.append(first)
        }
        if Int.random(in: 0..<10, using: &rng) < 4,
           let second = tagPool.randomElement(using: &rng),
           second != picked.first {
            picked.append(second)
        }
        return MoodEntry(createdAt: date,
                         mood: mood,
                         intensity: Int.random(in: 1...5, using: &rng),
                         note: note,
                         tags: picked)
    }

    private static func notes(for mood: Mood) -> [String] {
        switch mood {
        case .joy:
            return [
                "和朋友吃饭，笑了很多次。",
                "把拖了很久的事情做完了，心里轻飘飘的。",
                "路过花店，给自己买了一小束。",
                "收到很久没联系的人的消息。",
                "今天的天空很好看，多看了两眼。"
            ]
        case .calm:
            return [
                "下雨天，听了一会儿雨声。",
                "泡了茶，看完一章书。",
                "慢慢走回家，路灯一盏一盏亮起来。",
                "什么都没做，也很好。",
                "把桌面收拾干净，心也跟着安静了。"
            ]
        case .energy:
            return [
                "跑了五公里，风在耳边。",
                "今天效率很高，把清单划掉了大半。",
                "想把房间重新布置一遍。",
                "新的事情开始了，有点兴奋。",
                "一口气爬到了山顶。"
            ]
        case .tired:
            return [
                "加班到很晚，只想躺下。",
                "开了一天会，人有点空。",
                "地铁上差点睡着。",
                "事情太多，来不及喘气。",
                "肩膀有点酸，想早点睡。"
            ]
        case .low:
            return [
                "不知道怎么了，有一点点低落。",
                "想起一些旧事。",
                "话到嘴边又咽回去了。",
                "今天不太想说话。",
                "心里像下了一场小雨。"
            ]
        case .anxious:
            return [
                "明天要交的东西还没准备好。",
                "心里悬着一件事，落不下来。",
                "反复检查了三遍还是不放心。",
                "有点慌，深呼吸。",
                "担心的事情很多，一件件来吧。"
            ]
        }
    }

    private static func tags(for mood: Mood) -> [String] {
        switch mood {
        case .joy: return ["日常", "朋友", "美食", "天气", "小确幸"]
        case .calm: return ["夜晚", "独处", "阅读", "天气", "散步"]
        case .energy: return ["运动", "工作", "学习", "旅行", "早起"]
        case .tired: return ["工作", "加班", "熬夜", "通勤", "家人"]
        case .low: return ["独处", "夜晚", "家人", "回忆", "天气"]
        case .anxious: return ["工作", "学习", "考试", "夜晚", "担心"]
        }
    }
}
