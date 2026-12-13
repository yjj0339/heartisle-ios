import SwiftUI

struct BreatheView: View {
    @EnvironmentObject private var store: IslandStore
    @Environment(\.dismiss) private var dismiss

    @State private var startDate = Date()
    @State private var finished = false
    @State private var stopped = false

    private let phaseSeconds: Double = 4
    private let cycleCount = 4
    private let phases = ["吸气", "屏息", "呼气", "屏息"]

    private var totalSeconds: Double { Double(cycleCount) * phaseSeconds * 4 }

    var body: some View {
        ZStack {
            AuroraBackground()
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let elapsed = stopped ? 0 : max(0, timeline.date.timeIntervalSince(startDate))
                let progress = min(1, elapsed / totalSeconds)
                VStack(spacing: 22) {
                    Spacer(minLength: 24)
                    VStack(spacing: 6) {
                        Text(finished ? "做得很好" : "呼吸练习")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.textPrimary)
                        Text(finished ? "这一分钟，你陪了自己一会儿" : "跟着光圈的节奏，慢慢来")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    ZStack {
                        Circle()
                            .strokeBorder(Theme.ink.opacity(0.08), lineWidth: 3)
                            .frame(width: 264, height: 264)
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(Theme.mint, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .frame(width: 264, height: 264)
                            .rotationEffect(.degrees(-90))
                        AuraOrb(palette: Mood.calm.palette, size: 196 * orbScale(elapsed))
                        VStack(spacing: 4) {
                            Text(finished ? "完成" : phases[phaseIndex(elapsed)])
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                            Text(finished ? "4 轮 · 64 秒" : "第 \(cycleIndex(elapsed)) / \(cycleCount) 轮")
                                .font(.system(size: 12, design: .rounded))
                                .opacity(0.75)
                        }
                        .foregroundStyle(Theme.ink)
                    }
                    HStack(spacing: 8) {
                        ForEach(0..<4, id: \.self) { index in
                            Capsule()
                                .fill(!finished && phaseIndex(elapsed) == index ? Theme.mint : Theme.ink.opacity(0.15))
                                .frame(width: !finished && phaseIndex(elapsed) == index ? 22 : 8, height: 8)
                        }
                    }
                    Text(finished ? "要把这次平静记下来吗？" : "吸气 4 秒 · 屏息 4 秒 · 呼气 4 秒 · 屏息 4 秒")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    VStack(spacing: 12) {
                        if finished {
                            Button {
                                store.addEntry(mood: .calm, intensity: 3,
                                               note: "完成了一次呼吸练习，把自己放回平稳。",
                                               tags: ["正念"])
                                Haptics.success()
                                dismiss()
                            } label: {
                                Text("记下这次平静")
                            }
                            .buttonStyle(GlowButtonStyle())
                        }
                        Button {
                            stopped = true
                            dismiss()
                        } label: {
                            Text(finished ? "先这样" : "提前结束")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 26)
                }
            }
        }
        .onAppear {
            startDate = Date()
            Task {
                try? await Task.sleep(nanoseconds: UInt64(totalSeconds * 1_000_000_000))
                guard !stopped else { return }
                withAnimation(.snappy(duration: 0.4)) {
                    finished = true
                }
                Haptics.success()
            }
        }
    }

    private func phaseIndex(_ elapsed: Double) -> Int {
        Int(elapsed / phaseSeconds) % 4
    }

    private func cycleIndex(_ elapsed: Double) -> Int {
        min(cycleCount, Int(elapsed / (phaseSeconds * 4)) + 1)
    }

    private func orbScale(_ elapsed: Double) -> Double {
        if finished { return 1.0 }
        let t = elapsed.truncatingRemainder(dividingBy: phaseSeconds * 4) / phaseSeconds
        switch t {
        case 0..<1: return 0.7 + 0.3 * t
        case 1..<2: return 1.0
        case 2..<3: return 1.0 - 0.3 * (t - 2)
        default: return 0.7
        }
    }
}
