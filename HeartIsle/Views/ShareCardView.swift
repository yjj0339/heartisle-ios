import SwiftUI
import UIKit

struct ShareCardView: View {
    @EnvironmentObject private var store: IslandStore
    @Environment(\.dismiss) private var dismiss

    @State private var imageURL: URL?

    private var monthEntries: [MoodEntry] {
        store.state.entries.filter {
            Calendar.current.isDate($0.createdAt, equalTo: Date(), toGranularity: .month)
        }
    }

    private var monthStats: MoodStats {
        MoodStats(entries: monthEntries)
    }

    private var topMood: Mood? {
        monthStats.distribution.first?.mood
    }

    var body: some View {
        ZStack {
            AuroraBackground()
            ScrollView {
                VStack(spacing: 22) {
                    HStack {
                        Text("本月月卡")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                        }
                        .buttonStyle(SoftIconButton())
                    }
                    card
                    if let imageURL {
                        ShareLink(item: imageURL, preview: SharePreview(title: Text("心屿月卡"), image: Image(uiImage: UIImage(contentsOfFile: imageURL.path) ?? UIImage()))) {
                            Text("分享或保存这张月卡")
                        }
                        .buttonStyle(GlowButtonStyle())
                    } else {
                        ProgressView()
                            .tint(Theme.mint)
                            .frame(height: 54)
                    }
                    Text("图片只在这台手机上生成，不会上传。")
                        .font(.system(size: 11, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
        .task {
            render()
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.mint)
                Text("心屿 · 月卡")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(CN.monthTitle.string(from: Date()))
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("\(monthStats.totalCount)")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.ink)
                Text(monthStats.totalCount > 0 ? "次心情，落在 \(monthStats.recordedDays) 个日子里" : "这个月还没有记录，从今日开始吧")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
            if let topMood {
                HStack(spacing: 8) {
                    MoodBadge(mood: topMood)
                    Text(topMood.insightLine)
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            if !monthStats.topTags.isEmpty {
                HStack(spacing: 6) {
                    ForEach(monthStats.topTags.prefix(3)) { item in
                        Text(item.tag)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.white.opacity(0.6)))
                    }
                }
            }
            Divider()
                .overlay(Theme.ink.opacity(0.08))
            HStack {
                Text("把日子过成自己的屿海")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.gold)
            }
        }
        .padding(26)
        .frame(width: 340, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFDFCF6), Color(hex: 0xEAF6F0), Color(hex: 0xE4EDF8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .strokeBorder(Color.white.opacity(0.8), lineWidth: 1.2)
        }
        .shadow(color: Theme.ink.opacity(0.1), radius: 22, y: 12)
    }

    @MainActor
    private func render() {
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        guard let image = renderer.uiImage, let data = image.pngData() else { return }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("心屿月卡-\(CN.monthTitle.string(from: Date())).png")
        try? data.write(to: url, options: .atomic)
        imageURL = url
    }
}
