import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: IslandStore

    @State private var selectedMood: Mood?
    @State private var intensity: Double = 4
    @State private var note = ""
    @State private var selectedTags: Set<String> = []
    @State private var showToast = false
    @State private var savePulse = 0
    @State private var detailEntry: MoodEntry?
    @State private var didPrefill = false
    @State private var showBreathe = false
    @State private var showIsland = false
    @State private var unlockToast: Achievement?
    @State private var lineIndex = 0

    private let tagPool = ["工作", "学习", "家人", "朋友", "运动", "天气", "美食", "夜晚", "独处", "散步"]

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                AuroraBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        hero
                        companionCard
                        breatheStrip
                        composeCard
                        echoCard
                        todaySection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 44)
                }
                .scrollIndicators(.hidden)
                if showToast {
                    toast
                }
                if unlockToast != nil {
                    achievementToast
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(item: $detailEntry) { entry in
            EntryDetailView(entryID: entry.id)
        }
        .sheet(isPresented: $showBreathe) {
            BreatheView()
        }
        .sheet(isPresented: $showIsland) {
            IslandDetailView()
        }
        .sensoryFeedback(.selection, trigger: selectedMood)
        .sensoryFeedback(.success, trigger: savePulse)
        .onAppear {
            prefillIfNeeded()
            checkAchievements()
        }
        .onChange(of: store.state.entries.count) { _, _ in
            checkAchievements()
        }
    }

    // MARK: - 顶部

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(CN.greeting())
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Text("\(CN.longDate(Date())) · \(store.state.profileName.isEmpty ? "旅人" : store.state.profileName)")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            StreakBadge(days: store.stats.streak)
                .padding(.top, 6)
        }
        .padding(.top, 8)
    }

    private var activeMood: Mood {
        selectedMood ?? todayPrimaryMood ?? .calm
    }

    private var todayPrimaryMood: Mood? {
        store.todayEntries.first?.mood
    }

    private var islandState: IslandState {
        IslandState.compute(entries: store.state.entries, stats: store.stats)
    }

    private var hero: some View {
        VStack(spacing: 6) {
            IslandSceneView(state: islandState, height: 220)
                .onTapGesture {
                    Haptics.impact()
                    showIsland = true
                }
            if let mood = selectedMood ?? todayPrimaryMood {
                HStack(spacing: 4) {
                    Image(systemName: mood.symbol)
                        .font(.system(size: 12, weight: .semibold))
                    Text(mood.label)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(mood.color)
            } else {
                Text("岛上还没有今天的讯号")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }

    private var companionCard: some View {
        let lines = Companion.lines(entries: store.state.entries, stats: store.stats, island: islandState)
        let current = lines.isEmpty ? "……" : lines[min(lineIndex, lines.count - 1)]
        return Button {
            Haptics.impact()
            withAnimation(.snappy(duration: 0.2)) {
                lineIndex = (lineIndex + 1) % max(lines.count, 1)
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "quote.bubble.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.violet)
                    .padding(.top, 1)
                VStack(alignment: .leading, spacing: 3) {
                    Text("小屿说")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.violet)
                    Text(current)
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                        .lineSpacing(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textSecondary.opacity(0.5))
                    .padding(.top, 4)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.tileFill))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Theme.tileStroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 记录卡片

    private var breatheStrip: some View {
        Button {
            Haptics.impact()
            showBreathe = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Theme.mint.opacity(0.16))
                    Image(systemName: "wind")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.mint)
                }
                .frame(width: 38, height: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text("呼吸练习")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                    Text("一分钟，跟着光圈把心放慢")
                        .font(.system(size: 11, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary.opacity(0.7))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.tileFill))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Theme.tileStroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var composeCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "此刻的心情", subtitle: "点一个最接近的")
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(Mood.allCases) { mood in
                        MoodCell(mood: mood, selected: selectedMood == mood) {
                            Haptics.impact()
                            withAnimation(.snappy(duration: 0.25)) {
                                selectedMood = mood
                            }
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("情绪强度")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        LevelDots(level: Int(intensity), tint: activeMood.color)
                    }
                    Slider(value: $intensity, in: 1...5, step: 1)
                        .tint(activeMood.color)
                }
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 5) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 10, weight: .semibold))
                        Text("今日一问 · \(DailyPrompt.prompt(for: Date(), mood: activeMood))")
                            .lineLimit(1)
                    }
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                    TextField("写一句话，留给今天…", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                        .font(.system(size: 15, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.tileFill))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.tileStroke, lineWidth: 1))
                        .onChange(of: note) { _, newValue in
                            if newValue.count > 200 {
                                note = String(newValue.prefix(200))
                            }
                        }
                    Text("\(note.count)/200")
                        .font(.system(size: 10, design: .rounded))
                        .foregroundStyle(Theme.textSecondary.opacity(0.7))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(tagPool, id: \.self) { tag in
                            Button {
                                if selectedTags.contains(tag) {
                                    selectedTags.remove(tag)
                                } else {
                                    selectedTags.insert(tag)
                                }
                                Haptics.impact()
                            } label: {
                                TagChip(text: tag, isOn: selectedTags.contains(tag), tint: activeMood.color)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
                Button {
                    save()
                } label: {
                    Text(selectedMood == nil ? "先选一个心情" : "记下来 · 放进今天")
                }
                .buttonStyle(GlowButtonStyle(tint: activeMood.color))
                .disabled(selectedMood == nil)
                .opacity(selectedMood == nil ? 0.55 : 1)
            }
        }
    }

    private var toast: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
            Text("已经放进今天的小岛")
        }
        .font(.system(size: 13, weight: .semibold, design: .rounded))
        .foregroundStyle(Color(hex: 0x081018))
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Capsule().fill(Theme.mint))
        .shadow(color: Theme.mint.opacity(0.4), radius: 12, y: 6)
        .padding(.top, 56)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - 今天的记录

    private var todaySection: some View {
        let entries = store.todayEntries
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "今天的记录",
                          subtitle: entries.isEmpty ? "还没有，从上面开始吧" : "已经放进小岛 \(entries.count) 次心情")
            ForEach(entries) { entry in
                EntryRow(entry: entry) {
                    detailEntry = entry
                }
            }
        }
    }

    private var echoCard: some View {
        Group {
            if let echo = echoEntry {
                Button {
                    Haptics.impact()
                    detailEntry = echo.entry
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Theme.gold.opacity(0.12))
                                .frame(width: 38, height: 38)
                            Image(systemName: "clock.arrow.2.circlepath")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Theme.gold)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("那天的你")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(Theme.gold)
                            Text("\(echo.days) 天前 · \(echo.entry.mood.label) · \(echo.entry.displayTitle)")
                                .font(.system(size: 12, design: .rounded))
                                .foregroundStyle(Theme.textSecondary)
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary.opacity(0.5))
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.tileFill))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.tileStroke, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var echoEntry: (days: Int, entry: MoodEntry)? {
        let cal = Calendar.current
        let now = Date()
        for target in [365, 30, 7] {
            guard let anchor = cal.date(byAdding: .day, value: -target, to: now) else { continue }
            let window: TimeInterval = 2 * 86400
            if let match = store.state.entries.min(by: {
                abs($0.createdAt.timeIntervalSince(anchor)) < abs($1.createdAt.timeIntervalSince(anchor))
            }), abs(match.createdAt.timeIntervalSince(anchor)) < window {
                return (target, match)
            }
        }
        return nil
    }

    private var achievementToast: some View {
        Group {
            if let toast = unlockToast {
                VStack {
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: toast.symbol)
                            .font(.system(size: 15))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("点亮新星章")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.85))
                            Text(toast.title)
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.white)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Theme.gold))
                    .shadow(color: Theme.gold.opacity(0.4), radius: 12, y: 4)
                    .padding(.bottom, 20)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    // MARK: - 动作

    private func save() {
        guard let mood = selectedMood else { return }
        store.addEntry(mood: mood, intensity: Int(intensity), note: note, tags: Array(selectedTags).sorted())
        Haptics.success()
        savePulse += 1
        withAnimation(.snappy(duration: 0.3)) {
            selectedMood = nil
            intensity = 4
            note = ""
            selectedTags = []
            showToast = true
        }
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            withAnimation(.easeOut(duration: 0.25)) {
                showToast = false
            }
        }
    }

    private func prefillIfNeeded() {
        guard !didPrefill else { return }
        didPrefill = true
        guard store.isDemo, selectedMood == nil, note.isEmpty else { return }
        selectedMood = .calm
        intensity = 4
        note = "夜里散步回来，风是软的，想把这一刻收进口袋。"
        selectedTags = ["夜晚", "散步"]
    }

    private func checkAchievements() {
        let island = IslandState.compute(entries: store.state.entries, stats: store.stats)
        let unlocked = Achievement.computeUnlocked(entries: store.state.entries, stats: store.stats, island: island)
        let seen = Set(store.state.seenAchievements)

        if seen.isEmpty && !unlocked.isEmpty {
            store.markAchievementsSeen(unlocked.map(\.id))
            return
        }

        guard let new = unlocked.first(where: { !seen.contains($0.id) }) else { return }
        withAnimation(.snappy(duration: 0.3)) {
            unlockToast = new
        }
        store.markAchievementsSeen([new.id])
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            withAnimation(.easeOut(duration: 0.25)) {
                unlockToast = nil
            }
        }
    }
}

struct MoodCell: View {
    let mood: Mood
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: mood.symbol)
                    .font(.system(size: 19, weight: .semibold))
                Text(mood.label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(selected ? mood.color.opacity(0.3) : Theme.tileFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(selected ? mood.color.opacity(0.85) : Theme.tileStroke, lineWidth: 1)
            )
            .foregroundStyle(selected ? mood.color : Theme.textSecondary)
        }
        .buttonStyle(.plain)
    }
}

struct EntryRow: View {
    let entry: MoodEntry
    var onTap: (() -> Void)?

    var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: 12) {
                MoodGlyph(mood: entry.mood, size: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text(entry.displayTitle)
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Text("\(CN.timeHM.string(from: entry.createdAt)) · \(entry.mood.label)")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                LevelDots(level: entry.intensity, tint: entry.mood.color)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.tileFill))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.tileStroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
