import SwiftUI

struct MonthGroup: Identifiable {
    let id: String
    let title: String
    let entries: [MoodEntry]
}

struct ReviewView: View {
    @EnvironmentObject private var store: IslandStore

    @State private var query = ""
    @State private var detailEntry: MoodEntry?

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
        } else if groups.isEmpty {
            ScrollView {
                EmptyHint(icon: "magnifyingglass",
                          title: "没有找到相关的记录",
                          text: "换个词试试，或者清空搜索")
                    .padding(24)
                    .padding(.top, 80)
            }
        } else {
            List {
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

    private var filteredEntries: [MoodEntry] {
        let base = store.sortedEntries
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
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white.opacity(0.05)))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.cardStroke, lineWidth: 1))
    }
}
