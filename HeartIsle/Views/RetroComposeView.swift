import SwiftUI

struct RetroComposeView: View {
    @EnvironmentObject private var store: IslandStore
    @Environment(\.dismiss) private var dismiss

    let day: Date

    @State private var selectedMood: Mood?
    @State private var intensity: Double = 3
    @State private var note = ""
    @State private var selectedTags: Set<String> = []

    private let tagPool = ["工作", "学习", "家人", "朋友", "运动", "天气", "美食", "夜晚", "独处", "散步"]

    private var activeMood: Mood { selectedMood ?? .calm }

    var body: some View {
        ZStack {
            AuroraBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    GlassCard {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "那天的心情", subtitle: "想起来多少写多少")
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
                            TextField("那天发生了什么…", text: $note, axis: .vertical)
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
                                Text(selectedMood == nil ? "先选一个心情" : "补上这一天")
                            }
                            .buttonStyle(GlowButtonStyle(tint: activeMood.color))
                            .disabled(selectedMood == nil)
                            .opacity(selectedMood == nil ? 0.55 : 1)
                        }
                    }
                    Text("补记只会给这一天添上记录，不会动别的日子。")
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

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("补记")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Text("\(CN.fullDate.string(from: day)) \(CN.weekday(for: day))")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(SoftIconButton())
            .padding(.top, 4)
        }
    }

    private func save() {
        guard let mood = selectedMood else { return }
        let cal = Calendar.current
        let time = cal.dateComponents([.hour, .minute], from: Date())
        var comps = cal.dateComponents([.year, .month, .day], from: day)
        comps.hour = time.hour
        comps.minute = time.minute
        let date = cal.date(from: comps) ?? day
        store.addEntry(mood: mood, intensity: Int(intensity), note: note, tags: Array(selectedTags).sorted(), date: date)
        Haptics.success()
        dismiss()
    }
}