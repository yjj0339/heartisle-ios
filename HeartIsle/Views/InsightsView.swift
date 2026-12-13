import SwiftUI
import Charts

struct InsightsView: View {
    @EnvironmentObject private var store: IslandStore

    @State private var insight: InsightResult?
    @State private var generating = false
    @State private var showShareCard = false
    @State private var observations: [Observation] = []

    private var stats: MoodStats { store.stats }

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        statRow
                        insightCard
                        patternCard
                        trendCard
                        donutCard
                        tagCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 44)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            await generate()
            observations = PatternEngine.observations(store.state.entries)
        }
        .sheet(isPresented: $showShareCard) {
            ShareCardView()
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("洞察")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Text("看见情绪的潮汐")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            Button {
                showShareCard = true
                Haptics.impact()
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
            .buttonStyle(SoftIconButton())
            .padding(.top, 8)
        }
        .padding(.top, 8)
    }

    private var statRow: some View {
        HStack(spacing: 10) {
            StatPill(value: "\(stats.streak)", label: "连续天数")
            StatPill(value: "\(stats.totalCount)", label: "条记录")
            StatPill(value: String(format: "%.1f", stats.averageIntensity), label: "平均强度")
        }
    }

    private var insightCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 5) {
                        Image(systemName: insight?.source == .apple ? "sparkles" : "wand.and.stars")
                            .font(.system(size: 11, weight: .semibold))
                        Text(insight?.source == .apple ? "Apple 智能" : "本机生成")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(Theme.mint)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Theme.mint.opacity(0.12)))
                    Spacer()
                    Button {
                        Task { await generate() }
                    } label: {
                        HStack(spacing: 4) {
                            if generating {
                                ProgressView()
                                    .controlSize(.mini)
                                    .tint(Theme.textSecondary)
                            }
                            Text(generating ? "正在生成" : "重新生成")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                        }
                        .foregroundStyle(Theme.textSecondary)
                    }
                    .disabled(generating)
                }
                Text(insight?.text ?? stats.weekInsight)
                    .font(.system(size: 15, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .lineSpacing(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var patternCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "心屿懂你", subtitle: "用得越久，看得越清楚")
                if observations.isEmpty {
                    Text("再记几天，心屿就能看出你的节奏。")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                } else {
                    ForEach(observations) { obs in
                        HStack(alignment: .top, spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(Theme.mint.opacity(0.1))
                                    .frame(width: 30, height: 30)
                                Image(systemName: obs.icon)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.mint)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(obs.title)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundStyle(Theme.textPrimary)
                                Text(obs.text)
                                    .font(.system(size: 12, design: .rounded))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                    }
                }
            }
        }
    }

    private var trendCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "最近两周", subtitle: "情绪的温度曲线")
                if stats.trend.isEmpty {
                    EmptyHint(icon: "chart.xyaxis.line",
                              title: "还没有足够的记录",
                              text: "多记几天，这里会出现一条属于你的曲线")
                } else {
                    Chart(stats.trend) { point in
                        AreaMark(
                            x: .value("日期", point.date),
                            y: .value("温度", point.score)
                        )
                        .foregroundStyle(
                            LinearGradient(colors: [Theme.mint.opacity(0.32), Color.clear],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .interpolationMethod(.catmullRom)
                        LineMark(
                            x: .value("日期", point.date),
                            y: .value("温度", point.score)
                        )
                        .foregroundStyle(
                            LinearGradient(colors: [Theme.mint, Theme.violet],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                        .interpolationMethod(.catmullRom)
                        PointMark(
                            x: .value("日期", point.date),
                            y: .value("温度", point.score)
                        )
                        .foregroundStyle(Theme.mint)
                        .symbolSize(16)
                    }
                    .chartYScale(domain: 0.5...5.5)
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: 5)) { _ in
                            AxisGridLine().foregroundStyle(Theme.ink.opacity(0.07))
                            AxisValueLabel(format: .dateTime.month().day(), centered: false)
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(values: [1, 2, 3, 4, 5]) { _ in
                            AxisGridLine().foregroundStyle(Theme.ink.opacity(0.06))
                        }
                    }
                    .frame(height: 190)
                }
            }
        }
    }

    private var donutCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "情绪构成", subtitle: "每一种都值得被看见")
                if stats.distribution.isEmpty {
                    EmptyHint(icon: "chart.pie",
                              title: "还没有可以统计的心情",
                              text: "记录几次之后，这里会变成一张小小的星盘")
                } else {
                    HStack(spacing: 16) {
                        Chart(stats.distribution) { item in
                            SectorMark(
                                angle: .value("次数", item.count),
                                innerRadius: .ratio(0.62),
                                angularInset: 2
                            )
                            .cornerRadius(4)
                            .foregroundStyle(item.mood.color)
                        }
                        .chartLegend(.hidden)
                        .frame(width: 148, height: 148)

                        VStack(alignment: .leading, spacing: 7) {
                            ForEach(stats.distribution.prefix(6)) { item in
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(item.mood.color)
                                        .frame(width: 8, height: 8)
                                    Text(item.mood.label)
                                        .font(.system(size: 12, design: .rounded))
                                        .foregroundStyle(Theme.textSecondary)
                                    Spacer()
                                    Text("\(item.count)")
                                        .font(.system(size: 12, weight: .medium, design: .rounded).monospacedDigit())
                                        .foregroundStyle(Theme.textPrimary)
                                    Text(percentText(item))
                                        .font(.system(size: 10, design: .rounded))
                                        .foregroundStyle(Theme.textSecondary.opacity(0.8))
                                        .frame(width: 32, alignment: .trailing)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var tagCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "常出现的标签", subtitle: "它们常常陪着你")
                if stats.topTags.isEmpty {
                    Text("还没有标签。记录时点几个，就能看见它们。")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 82), spacing: 8)],
                              alignment: .leading, spacing: 8) {
                        ForEach(stats.topTags) { item in
                            HStack(spacing: 5) {
                                Text(item.tag)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundStyle(Theme.textPrimary)
                                Text("\(item.count)")
                                    .font(.system(size: 11, design: .rounded))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(Capsule().fill(Theme.tileFill))
                            .overlay(Capsule().strokeBorder(Theme.tileStroke, lineWidth: 1))
                        }
                    }
                }
            }
        }
    }

    private func percentText(_ item: MoodCount) -> String {
        guard stats.totalCount > 0 else { return "0%" }
        let percent = Double(item.count) / Double(stats.totalCount) * 100
        return "\(Int(percent.rounded()))%"
    }

    private func generate() async {
        guard !generating else { return }
        generating = true
        let result = await InsightEngine.insight(for: stats)
        insight = result
        generating = false
    }
}
