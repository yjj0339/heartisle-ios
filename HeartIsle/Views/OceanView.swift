import SwiftUI

struct OceanView: View {
    @EnvironmentObject private var store: IslandStore

    @State private var filter: Mood?
    @State private var detailEntry: MoodEntry?

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        statRow
                        starMapCard
                        filterRow
                        heatmapCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 44)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(item: $detailEntry) { entry in
            EntryDetailView(entryID: entry.id)
        }
    }

    private var headlineMood: Mood {
        filter ?? store.stats.distribution.first?.mood ?? .calm
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("屿海")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Text("每一颗星，都是一次被记住的心情")
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(.top, 8)
    }

    private var statRow: some View {
        HStack(spacing: 10) {
            StatPill(value: "\(store.stats.totalCount)", label: "条记录")
            StatPill(value: "\(store.stats.recordedDays)", label: "个日子")
            StatPill(value: "\(store.stats.streak)", label: "连续天数")
        }
    }

    private var starMapCard: some View {
        GlassCard(corner: 28) {
            VStack(alignment: .leading, spacing: 8) {
                SectionHeader(title: "心情星图", subtitle: "点一颗星，看看那一天")
                GeometryReader { geo in
                    ZStack {
                        StarMapBackdrop(entries: displayedEntries, unit: stableUnit)
                        ForEach(displayedEntries) { entry in
                            Button {
                                detailEntry = entry
                                Haptics.impact()
                            } label: {
                                StarDot(mood: entry.mood)
                            }
                            .buttonStyle(.plain)
                            .position(position(for: entry.id, in: geo.size))
                        }
                    }
                }
                .frame(height: 300)
                if displayedEntries.isEmpty {
                    Text("这片星图还在等第一颗星")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    withAnimation(.snappy(duration: 0.2)) { filter = nil }
                } label: {
                    TagChip(text: "全部", isOn: filter == nil, tint: Theme.mint)
                }
                .buttonStyle(.plain)
                ForEach(Mood.allCases) { mood in
                    Button {
                        withAnimation(.snappy(duration: 0.2)) { filter = mood }
                    } label: {
                        TagChip(text: mood.label, isOn: filter == mood, tint: mood.color)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var heatmapCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "最近 12 周", subtitle: "每一天的底色")
                let weeks = Heatmap.weeks(endingAt: Date(), count: 12, summaries: store.stats.daySummaries)
                HeatmapGrid(weeks: weeks)
                HeatmapLegend()
            }
        }
    }

    private var displayedEntries: [MoodEntry] {
        let base = store.state.entries.sorted { $0.createdAt < $1.createdAt }
        if let filter {
            return base.filter { $0.mood == filter }.suffix(140).map { $0 }
        }
        return base.suffix(140).map { $0 }
    }

    private func stableUnit(_ id: UUID, salt: UInt64) -> Double {
        var hash: UInt64 = 1469598103934665603 ^ salt
        for byte in id.uuidString.utf8 {
            hash = (hash ^ UInt64(byte)) &* 1099511628211
        }
        return Double(hash % 10_000) / 10_000.0
    }

    private func position(for id: UUID, in size: CGSize) -> CGPoint {
        CGPoint(x: (0.06 + 0.88 * stableUnit(id, 1)) * size.width,
                y: (0.08 + 0.84 * stableUnit(id, 2)) * size.height)
    }
}

struct StarDot: View {
    let mood: Mood

    var body: some View {
        ZStack {
            Circle()
                .fill(mood.color.opacity(0.28))
                .frame(width: 26, height: 26)
                .blur(radius: 4)
            Circle()
                .fill(mood.color)
                .frame(width: 9, height: 9)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 0.8))
        }
    }
}

struct StarMapBackdrop: View {
    let entries: [MoodEntry]
    let unit: (UUID, UInt64) -> Double

    private static let dust: [AuroraStar] = AuroraStar.makeStars(count: 70, seed: 1234)

    var body: some View {
        Canvas { context, size in
            for star in Self.dust {
                let rect = CGRect(x: star.x * size.width, y: star.y * size.height, width: 1.4, height: 1.4)
                context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.35 * star.baseAlpha)))
            }
            var path = Path()
            var started = false
            for entry in entries {
                let p = point(for: entry.id, in: size)
                if started {
                    path.addLine(to: p)
                } else {
                    path.move(to: p)
                    started = true
                }
            }
            context.stroke(path, with: .color(.white.opacity(0.08)), lineWidth: 0.6)
        }
    }

    private func point(for id: UUID, in size: CGSize) -> CGPoint {
        CGPoint(x: (0.06 + 0.88 * unit(id, 1)) * size.width,
                y: (0.08 + 0.84 * unit(id, 2)) * size.height)
    }
}

enum Heatmap {
    struct Cell: Identifiable {
        let date: Date
        let summary: DaySummary?

        var id: Date { date }
    }

    static func weeks(endingAt date: Date, count: Int, summaries: [DaySummary]) -> [[Cell]] {
        let cal = Calendar.current
        guard let thisWeekStart = weekStart(for: date, calendar: cal) else { return [] }
        var result: [[Cell]] = []
        for weekIndex in stride(from: count - 1, through: 0, by: -1) {
            guard let start = cal.date(byAdding: .day, value: -7 * weekIndex, to: thisWeekStart) else { continue }
            var week: [Cell] = []
            for offset in 0..<7 {
                guard let day = cal.date(byAdding: .day, value: offset, to: start) else { continue }
                let key = MoodEntry.dayFormatter.string(from: day)
                let summary = summaries.first { MoodEntry.dayFormatter.string(from: $0.date) == key }
                week.append(Cell(date: day, summary: summary))
            }
            result.append(week)
        }
        return result
    }

    private static func weekStart(for date: Date, calendar: Calendar) -> Date? {
        var cal = calendar
        cal.firstWeekday = 2
        let components = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return cal.date(from: components)
    }
}

struct HeatmapGrid: View {
    let weeks: [[Heatmap.Cell]]

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            VStack(spacing: 6) {
                ForEach(["一", "二", "三", "四", "五", "六", "日"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 9, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 10, height: 16)
                }
            }
            ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                VStack(spacing: 6) {
                    ForEach(week) { cell in
                        HeatCell(cell: cell)
                    }
                }
            }
        }
    }
}

struct HeatCell: View {
    let cell: Heatmap.Cell

    var body: some View {
        let cal = Calendar.current
        let isToday = cal.isDateInToday(cell.date)
        let isFuture = cal.startOfDay(for: cell.date) > cal.startOfDay(for: Date())
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(fillColor(isFuture: isFuture))
            .frame(width: 16, height: 16)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(isToday ? Color.white.opacity(0.7) : Color.white.opacity(0.05), lineWidth: 1)
            )
    }

    private func fillColor(isFuture: Bool) -> Color {
        guard !isFuture, let summary = cell.summary else {
            return Color.white.opacity(0.06)
        }
        let opacity = 0.45 + 0.13 * Double(min(summary.entryCount, 4))
        return summary.dominantMood.color.opacity(min(1.0, opacity))
    }
}

struct HeatmapLegend: View {
    var body: some View {
        HStack(spacing: 10) {
            ForEach(Mood.allCases) { mood in
                HStack(spacing: 4) {
                    Circle()
                        .fill(mood.color.opacity(0.8))
                        .frame(width: 6, height: 6)
                    Text(mood.label)
                        .font(.system(size: 9, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
    }
}
