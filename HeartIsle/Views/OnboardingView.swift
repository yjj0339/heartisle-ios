import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: IslandStore

    var forcePreview = false

    @State private var page = 0
    @State private var name = ""

    private struct Page {
        let title: String
        let text: String
        let mood: Mood
    }

    private let pages: [Page] = [
        Page(title: "把心情，放上小岛",
             text: "10 秒记下一次心情和一句话。\n不用坚持，想起来就记。",
             mood: .joy),
        Page(title: "看见自己的屿海",
             text: "每一次记录，都会变成一颗星。\n回头看时，会看见情绪的潮汐。",
             mood: .calm),
        Page(title: "只属于你，只留在本机",
             text: "没有账号，不上传云端。\n升级和备份，都是为了让记录不丢。",
             mood: .anxious)
    ]

    var body: some View {
        ZStack {
            AuroraBackground()
            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        pageView(item)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                bottomBar
            }
        }
    }

    private func pageView(_ item: Page) -> some View {
        VStack(spacing: 26) {
            Spacer(minLength: 30)
            AuraOrb(palette: item.mood.palette, size: 230)
            VStack(spacing: 12) {
                Text(item.title)
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                Text(item.text)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
            }
            .padding(.horizontal, 32)
            Spacer()
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Theme.mint : Color.white.opacity(0.2))
                        .frame(width: index == page ? 22 : 7, height: 7)
                        .animation(.snappy(duration: 0.25), value: page)
                }
            }
            if page == pages.count - 1 {
                TextField("怎么称呼你？（可以不填）", text: $name)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 15, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.06)))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.cardStroke, lineWidth: 1))
            }
            Button {
                advance()
            } label: {
                Text(page < pages.count - 1 ? "继续" : "开始使用")
            }
            .buttonStyle(GlowButtonStyle())
            Text("数据只保存在你的手机上")
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(Theme.textSecondary.opacity(0.8))
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 18)
    }

    private func advance() {
        if page < pages.count - 1 {
            withAnimation(.snappy(duration: 0.3)) {
                page += 1
            }
            Haptics.impact()
        } else {
            if !forcePreview {
                store.completeOnboarding(name: name)
            }
            Haptics.success()
        }
    }
}
