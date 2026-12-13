import SwiftUI

struct IslandDetailView: View {
    @EnvironmentObject private var store: IslandStore
    @Environment(\.dismiss) private var dismiss

    private var island: IslandState {
        IslandState.compute(entries: store.state.entries, stats: store.stats)
    }

    private var unlockedIDs: Set<String> {
        Set(Achievement.computeUnlocked(entries: store.state.entries,
                                        stats: store.stats,
                                        island: island).map(\.id))
    }

    var body: some View {
        ZStack {
            AuroraBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerBar
                    IslandSceneView(state: island, height: 260)
                    statRow
                    xpBar
                    achievementSection
                    Text("每记一次心情，小岛就长大一点。")
                        .font(.system(size: 11, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var headerBar: some View {
        HStack {
            Text("我的小岛")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(SoftIconButton())
        }
    }

    private var statRow: some View {
        HStack(spacing: 10) {
            StatPill(value: "\(island.xp)", label: "星光")
            StatPill(value: "Lv.\(island.level)", label: "等级")
            StatPill(value: "\(store.stats.streak)", label: "连击")
            StatPill(value: "\(store.stats.totalCount)", label: "记录")
        }
    }

    private var xpBar: some View {
        let nextXP = 60 * island.level * island.level
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("成长进度")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                Text("\(island.xp) / \(nextXP) 星光")
                    .font(.system(size: 11, design: .rounded).monospacedDigit())
                    .foregroundStyle(Theme.textSecondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.ink.opacity(0.08))
                    Capsule()
                        .fill(LinearGradient(colors: [Theme.mint, Theme.violet],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * CGFloat(island.xpProgress))
                }
            }
            .frame(height: 8)
        }
    }

    private var achievementSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "星章",
                          subtitle: "已点亮 \(unlockedIDs.count) / \(Achievement.all.count)")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(Achievement.all) { a in
                    let isUnlocked = unlockedIDs.contains(a.id)
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(isUnlocked ? Theme.mint.opacity(0.14) : Theme.ink.opacity(0.05))
                                .frame(width: 36, height: 36)
                            Image(systemName: isUnlocked ? a.symbol : "lock.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(isUnlocked ? Theme.mint : Theme.textSecondary.opacity(0.35))
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(a.title)
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(isUnlocked ? Theme.textPrimary : Theme.textSecondary.opacity(0.45))
                            Text(a.desc)
                                .font(.system(size: 10, design: .rounded))
                                .foregroundStyle(Theme.textSecondary.opacity(0.65))
                                .lineLimit(2)
                        }
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(isUnlocked ? Theme.tileFill : Color.clear))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(isUnlocked ? Theme.tileStroke : Theme.ink.opacity(0.06), lineWidth: 1))
                }
            }
        }
    }
}