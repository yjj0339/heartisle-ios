import SwiftUI

struct EntryDetailView: View {
    @EnvironmentObject private var store: IslandStore
    @Environment(\.dismiss) private var dismiss

    let entryID: UUID

    @State private var isEditing = false
    @State private var draftMood: Mood = .calm
    @State private var draftIntensity: Double = 3
    @State private var draftNote = ""
    @State private var showDeleteConfirm = false

    private var entry: MoodEntry? {
        store.state.entries.first { $0.id == entryID }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackground()
                if let entry {
                    ScrollView {
                        VStack(spacing: 18) {
                            header(entry)
                            if isEditing {
                                editCard
                            } else {
                                readCard(entry)
                            }
                        }
                        .padding(20)
                    }
                    .scrollIndicators(.hidden)
                } else {
                    ContentUnavailableView("这条记录已经不在了", systemImage: "sparkles")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                    .foregroundStyle(Theme.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if isEditing {
                        Button("保存") {
                            saveEdits()
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.mint)
                    } else {
                        Menu {
                            Button {
                                beginEditing()
                            } label: {
                                Label("编辑", systemImage: "pencil")
                            }
                            if let entry {
                                ShareLink(item: shareText(entry)) {
                                    Label("分享", systemImage: "square.and.arrow.up")
                                }
                            }
                            Button(role: .destructive) {
                                showDeleteConfirm = true
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .foregroundStyle(Theme.textPrimary)
                        }
                    }
                }
            }
            .alert("删除这条记录？", isPresented: $showDeleteConfirm) {
                Button("删除", role: .destructive) {
                    store.deleteEntry(id: entryID)
                    Haptics.impact(.medium)
                    dismiss()
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("删除后无法找回，但之前的备份里可能还留着。")
            }
        }
    }

    private func displayedMood(_ entry: MoodEntry) -> Mood {
        isEditing ? draftMood : entry.mood
    }

    private func displayedIntensity(_ entry: MoodEntry) -> Int {
        isEditing ? Int(draftIntensity) : entry.intensity
    }

    private func header(_ entry: MoodEntry) -> some View {
        VStack(spacing: 8) {
            AuraOrb(palette: displayedMood(entry).palette, size: 168)
                .frame(height: 192)
            Text(displayedMood(entry).label)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            LevelDots(level: displayedIntensity(entry), tint: displayedMood(entry).color)
            Text("\(CN.longDate(entry.createdAt)) · \(CN.timeHM.string(from: entry.createdAt))")
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Theme.textSecondary)
        }
    }

    private func readCard(_ entry: MoodEntry) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                if entry.note.isEmpty {
                    Text("这一天没有留下文字。")
                        .font(.system(size: 15, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                } else {
                    Text(entry.note)
                        .font(.system(size: 16, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                        .lineSpacing(6)
                }
                if !entry.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(entry.tags, id: \.self) { tag in
                                TagChip(text: tag)
                            }
                        }
                    }
                }
            }
        }
    }

    private var editCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(title: "心情", subtitle: "重新选一个也完全可以")
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(Mood.allCases) { mood in
                        Button {
                            draftMood = mood
                            Haptics.impact()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: mood.symbol)
                                    .font(.system(size: 12, weight: .semibold))
                                Text(mood.label)
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(draftMood == mood ? mood.color.opacity(0.2) : Color.white.opacity(0.05))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(draftMood == mood ? mood.color.opacity(0.8) : Theme.cardStroke, lineWidth: 1)
                            )
                            .foregroundStyle(draftMood == mood ? mood.color : Theme.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("情绪强度")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        LevelDots(level: Int(draftIntensity), tint: draftMood.color)
                    }
                    Slider(value: $draftIntensity, in: 1...5, step: 1)
                        .tint(draftMood.color)
                }
                TextEditor(text: $draftNote)
                    .scrollContentBackground(.hidden)
                    .font(.system(size: 15, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(minHeight: 120)
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.05)))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.cardStroke, lineWidth: 1))
            }
        }
    }

    private func beginEditing() {
        guard let entry else { return }
        draftMood = entry.mood
        draftIntensity = Double(entry.intensity)
        draftNote = entry.note
        withAnimation(.snappy(duration: 0.25)) {
            isEditing = true
        }
    }

    private func saveEdits() {
        guard var entry else { return }
        entry.mood = draftMood
        entry.intensity = Int(draftIntensity)
        entry.note = draftNote.trimmingCharacters(in: .whitespacesAndNewlines)
        store.updateEntry(entry)
        Haptics.success()
        withAnimation(.snappy(duration: 0.25)) {
            isEditing = false
        }
    }

    private func shareText(_ entry: MoodEntry) -> String {
        var parts = ["心屿 · \(CN.longDate(entry.createdAt))", "\(entry.mood.label)（强度 \(entry.intensity)/5）"]
        if !entry.note.isEmpty {
            parts.append(entry.note)
        }
        if !entry.tags.isEmpty {
            parts.append(entry.tags.map { "#\($0)" }.joined(separator: " "))
        }
        return parts.joined(separator: "\n")
    }
}
