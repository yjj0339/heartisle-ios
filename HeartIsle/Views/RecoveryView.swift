import SwiftUI

struct RecoveryView: View {
    @EnvironmentObject private var store: IslandStore

    var embedded: Bool = false

    @State private var pendingRestore: BackupInfo?
    @State private var showRestoreConfirm = false
    @State private var showStartEmptyConfirm = false
    @State private var errorText: String?
    @State private var exportURL: URL?

    var body: some View {
        ZStack {
            AuroraBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if !embedded {
                        gateHeader
                    }
                    statusCard
                    backupsCard
                    exportCard
                    dangerCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(embedded ? "备份与找回" : "")
        .navigationBarTitleDisplayMode(embedded ? .inline : .large)
        .onAppear {
            exportURL = store.exportDataURL()
        }
        .alert("恢复这份备份？", isPresented: $showRestoreConfirm, presenting: pendingRestore) { backup in
            Button("恢复", role: .destructive) {
                restore(backup)
            }
            Button("取消", role: .cancel) {}
        } message: { backup in
            Text("将用「\(backup.note)」替换现在的记录。恢复前会先给当前数据留一份安全副本。")
        }
        .alert("用空白档案重新开始？", isPresented: $showStartEmptyConfirm) {
            Button("重新开始", role: .destructive) {
                store.startEmptyArchive()
                Haptics.success()
                exportURL = store.exportDataURL()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("原来的文件会先存成一份「异常数据留存」，不会直接删掉。")
        }
        .alert("操作没有完成", isPresented: Binding(
            get: { errorText != nil },
            set: { if !$0 { errorText = nil } }
        )) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(errorText ?? "")
        }
    }

    private var gateHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("你的小岛还在")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Text("数据文件暂时读不出来，但我们没有清空它。可以从下面的备份里恢复，或者先导出一份原文件留底。")
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(5)
        }
        .padding(.top, 16)
    }

    private var statusCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: statusIcon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(statusColor)
                    Text(statusTitle)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                }
                Text(statusText)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(4)
                if case .ready = store.status {
                    HStack(spacing: 16) {
                        Label("\(store.state.entries.count) 条记录", systemImage: "doc.text")
                        Label("\(store.backups.count) 份备份", systemImage: "externaldrive")
                    }
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                }
            }
        }
    }

    private var backupsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "备份", subtitle: "最近保留 30 份")
                if store.backups.isEmpty {
                    Text("还没有备份。现在去设置里点一次「立即备份」也可以。")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                } else {
                    ForEach(store.backups.prefix(12)) { backup in
                        BackupRow(backup: backup) {
                            pendingRestore = backup
                            showRestoreConfirm = true
                        }
                        if backup.id != store.backups.prefix(12).last?.id {
                            Divider()
                                .overlay(Color.white.opacity(0.06))
                        }
                    }
                }
            }
        }
    }

    private var exportCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "留底", subtitle: "把数据握在自己手里")
                if let exportURL {
                    ShareLink(item: exportURL) {
                        Label("导出全部记录（JSON）", systemImage: "square.and.arrow.up")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.mint)
                    }
                }
                if case .recoveryNeeded = store.status, let damaged = store.exportDamagedFileURL() {
                    ShareLink(item: damaged) {
                        Label("导出原始数据文件", systemImage: "doc.badge.arrow.up")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.gold)
                    }
                }
            }
        }
    }

    private var dangerCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("重新开始")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Text("如果备份里的内容不是你想要的，也可以从一页空白开始。原文件会先留一份。")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(4)
                Button {
                    showStartEmptyConfirm = true
                } label: {
                    Text("用空白档案重新开始")
                }
                .buttonStyle(GlowButtonStyle(tint: Color(hex: 0xFF8A7A), height: 46))
                .padding(.top, 4)
            }
        }
    }

    private var statusIcon: String {
        switch store.status {
        case .ready: return "checkmark.seal.fill"
        case .recoveryNeeded: return "exclamationmark.triangle.fill"
        }
    }

    private var statusColor: Color {
        switch store.status {
        case .ready: return Theme.mint
        case .recoveryNeeded: return Theme.gold
        }
    }

    private var statusTitle: String {
        switch store.status {
        case .ready: return "档案状态良好"
        case .recoveryNeeded: return "需要你确认一下"
        }
    }

    private var statusText: String {
        switch store.status {
        case .ready:
            return "所有记录都在本机，保存时会自动留备份。"
        case .recoveryNeeded(let reason):
            return reason
        }
    }

    private func restore(_ backup: BackupInfo) {
        do {
            try store.restore(from: backup)
            Haptics.success()
            exportURL = store.exportDataURL()
        } catch {
            errorText = "恢复没有完成：\(error.localizedDescription)"
        }
    }
}

struct BackupRow: View {
    let backup: BackupInfo
    let onRestore: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(backup.note)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Text("\(CN.monthDay.string(from: backup.date)) \(CN.timeHM.string(from: backup.date)) · \(countText) · \(backup.sizeText)")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            Button("恢复", action: onRestore)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.mint)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Theme.mint.opacity(0.12)))
        }
        .padding(.vertical, 4)
    }

    private var countText: String {
        if let count = backup.entryCount {
            return "\(count) 条"
        }
        return "条数未知"
    }
}
