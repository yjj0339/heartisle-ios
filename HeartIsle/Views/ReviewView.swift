import SwiftUI

struct MonthGroup: Identifiable {
    let id: String
    let title: String
    let entries: [MoodEntry]
}

struct BackfillTarget: Identifiable {
    let id = UUID()
    let day: Date
}

struct ReviewView: View {
    @EnvironmentObject private var store: IslandStore

    @State private var query = ""
    @State private var detailEntry: MoodEntry?
    @State private var monthAnchor = Date()
    @State private var selectedDay: Date?
    @State private var backfillTarget: BackfillTarget?

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackground()
                content
            }
            .navigationTitle("回顾")
            .searchable(text: $query, prompt: "搜索心情或文字")
        }
        .sheet(item: $detailEntry) { entry in
            EntryDetailView(entryID: entry.id)
        }
        .sheet(item: $backfillTarget) { target in
            RetroComposeView(day: target.day)
        }
        .onAppear {
            guard store.isDemo, selectedDay == nil,
                  let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()) else { return }
            selectedDay = yesterday
        }
    }

    @ViewBuilder
    private var content: some View {
        if store.state.entries.isEmpty {
            ScrollView {
                EmptyHint(icon: "book.closed",
                          title: "还没有可以回顾的记录",
                          text: "去「今日」记下第一笔心情，这里会慢慢厚起来")
                    .padding(24)
                    .padding(.top, 80)
            }
        } else {
            List {
                Section {
                    MonthCalendarCard(anchor: $monthAnchor,
                                      selectedDay: $selectedDay,
                                      summaries: summaryByDay,
                                      onBackfill: { day in
                                          backfillTarget = BackfillTarget(day: day)
                                      })
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                }
                if groups.isEmpty {
                    Section {
                        EmptyHint(icon: "magnifyingglass",
                                  title: "没有相关记录",
                                  text: "在月历上换个日子，或换个关键词")
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }
                ForEach(groups) { group in
                    Section {
                        ForEach(group.entries) { entry in
                            ReviewRow(entry: entry)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    detailEntry = entry
                                }
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        store.deleteEntry(id: entry.id)
                                        Haptics.impact(.medium)
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                        }
                    } header: {
                        Text(group.title)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                            .textCase(nil)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private var summaryByDay: [String: DaySummary] {
        Dictionary(uniqueKeysWithValues: store.stats.daySummaries.map {
            (MoodEntry.dayFormatter.string(from: $0.date), $0)
        })
    }

    private var filteredEntries: [MoodEntry] {
        var base = store.sortedEntries
        if let selectedDay {
            base = base.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: selectedDay) }
        }
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return base }
        return base.filter { entry in
            entry.note.localizedCaseInsensitiveContains(trimmed)
                || entry.mood.label.contains(trimmed)
                || entry.tags.contains { $0.localizedCaseInsensitiveContains(trimmed) }
        }
    }

    private var groups: [MonthGroup] {
        let dict = Dictionary(grouping: filteredEntries) { CN.monthTitle.string(from: $0.createdAt) }
        return dict.map { key, entries in
            MonthGroup(id: key, title: key, entries: entries.sorted { $0.createdAt > $1.createdAt })
        }
        .sorted { ($0.entries.first?.createdAt ?? .distantPast) > ($1.entries.first?.createdAt ?? .distantPast) }
    }
}

struct MonthCalendarCard: View {
    @Binding var anchor: Date
    @Binding var selectedDay: Date?
    let summaries: [String: DaySummary]
    var onBackfill: ((Date) -> Void)? = nil

    private var calendar: Calendar {
        var cal = Calendar.current
        cal.firstWeekday = 2
        return cal
    }

    private var monthStart: Date {
        let comps = calendar.dateComponents([.year, .month], from: anchor)
        return calendar.date(from: comps) ?? anchor
    }

    private var daysInMonth: [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        return range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: monthStart) }
    }

    private var leadingBlanks: Int {
        let weekday = calendar.component(.weekday, from: monthStart)
        return (weekday - calendar.firstWeekday + 7) % 7
    }

    var body: some View {
        GlassCard(corner: 24) {
            VStack(spacing: 10) {
                HStack {
                    Button {
                        shift(-1)
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(SoftIconButton())
                    Spacer()
                    Text(CN.monthTitle.string(from: monthStart))
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Button {
                        shift(1)
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .buttonStyle(SoftIconButton())
                }
                HStack(spacing: 6) {
                    ForEach(["一", "二", "三", "四", "五", "六", "日"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 9, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
                    ForEach(Array(0..<leadingBlanks), id: \.self) { _ in
                        Color.clear.frame(height: 34)
                    }
                    ForEach(daysInMonth, id: \.self) { day in
                        dayCell(day)
                    }
                }
                if let picked = selectedDay {
                    HStack {
                        Text("\(CN.fullDate.string(from: picked)) 的记录")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        if calendar.startOfDay(for: picked) < calendar.startOfDay(for: Date()) {
                            Button("补记这一天") {
                                Haptics.impact()
                                onBackfill?(picked)
                            }
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.gold)
                        }
                        Button("显示整月") {
                            withAnimation(.snappy(duration: 0.2)) {
                                selectedDay = nil
                            }
                        }
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.mint)
                        .padding(.leading, 10)
                    }
                }
            }
        }
    }

    private func dayCell(_ day: Date) -> some View {
        let cal = Calendar.current
        let key = MoodEntry.dayFormatter.string(from: day)
        let summary = summaries[key]
        let isToday = cal.isDateInToday(day)
        let isFuture = cal.startOfDay(for: day) > cal.startOfDay(for: Date())
        let isSelected = selectedDay.map { cal.isDate($0, inSameDayAs: day) } ?? false
        return Button {
            withAnimation(.snappy(duration: 0.2)) {
                selectedDay = isSelected ? nil : day
            }
            Haptics.impact()
        } label: {
            Text("\(cal.component(.day, from: day))")
                .font(.system(size: 12, weight: summary != nil ? .semibold : .regular, design: .rounded))
                .foregroundStyle(isFuture ? Theme.textSecondary.opacity(0.45) : Theme.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: 34)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(summary.map { $0.dominantMood.color.opacity(isFuture ? 0.15 : 0.4) }
                              ?? Color.white.opacity(0.4))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(isSelected ? Theme.ink.opacity(0.75) : (isToday ? Theme.mint.opacity(0.8) : Color.clear),
                                      lineWidth: isSelected ? 1.6 : 1.2)
                )
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
    }

    private func shift(_ months: Int) {
        if let next = calendar.date(byAdding: .month, value: months, to: monthStart) {
            withAnimation(.snappy(duration: 0.25)) {
                anchor = next
            }
        }
    }
}

struct ReviewRow: View {
    let entry: MoodEntry

    var body: some View {
        HStack(spacing: 12) {
            MoodGlyph(mood: entry.mood, size: 40)
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.displayTitle)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Text("\(CN.monthDay.string(from: entry.createdAt)) \(CN.timeHM.string(from: entry.createdAt)) · \(entry.mood.label)")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            LevelDots(level: entry.intensity, tint: entry.mood.color)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.tileFill))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.tileStroke, lineWidth: 1))
    }
}
