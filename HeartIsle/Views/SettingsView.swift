import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: IslandStore

    @State private var nameDraft = ""
    @State private var reminderTime = Date()
    @State private var exportURL: URL?
    @State private var showDeniedAlert = false

    var body: some View {
        NavigationStack {
            Form {
                profileSection
                reminderSection
                dataSection
                intelligenceSection
                aboutSection
            }
            .scrollContentBackground(.hidden)
            .background {
                AuroraBackground()
            }
            .navigationTitle("我的")
            .onAppear(perform: syncDrafts)
            .onChange(of: store.exportRevision) { _, _ in
                exportURL = store.exportDataURL()
            }
            .alert("通知没有打开", isPresented: $showDeniedAlert) {
                Button("知道了", role: .cancel) {}
            } message: {
                Text("需要去系统设置里打开「心屿」的通知权限，才能收到每天的提醒。")
            }
        }
    }

    private var profileSection: some View {
        Section {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Theme.mint, Theme.violet],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                    Text(avatarText)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: 0x081018))
                }
                .frame(width: 54, height: 54)
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.state.profileName.isEmpty ? "还没有名字" : store.state.profileName)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                    Text("小岛主人")
                        .font(.system(size: 11, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
            }
            .padding(.vertical, 4)
            .listRowBackground(Theme.tileFill)

            HStack {
                TextField("给自己起个名字", text: $nameDraft)
                    .onSubmit {
                        store.setProfileName(nameDraft)
                    }
                Button("保存") {
                    store.setProfileName(nameDraft)
                    Haptics.impact()
                }
                .foregroundStyle(Theme.mint)
            }
            .listRowBackground(Theme.tileFill)
        } header: {
            Text("小岛主人")
        }
    }

    private var reminderSection: some View {
        Section {
            Toggle(isOn: Binding(
                get: { store.state.settings.reminderEnabled },
                set: { handleReminderToggle($0) }
            )) {
                Label("每天提醒我", systemImage: "bell.badge")
            }
            .listRowBackground(Theme.tileFill)
            DatePicker("提醒时间", selection: $reminderTime, displayedComponents: .hourAndMinute)
                .disabled(!store.state.settings.reminderEnabled)
                .onChange(of: reminderTime) { _, newValue in
                    guard store.state.settings.reminderEnabled else { return }
                    let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                    let hour = comps.hour ?? 21
                    let minute = comps.minute ?? 0
                    store.setReminder(enabled: true, hour: hour, minute: minute)
                    NotificationScheduler.scheduleDaily(hour: hour, minute: minute)
                }
                .listRowBackground(Theme.tileFill)
        } header: {
            Text("每日提醒")
        } footer: {
            Text("提醒只在这台手机上生成，不会上传。")
        }
    }

    private var dataSection: some View {
        Section {
            if let exportURL {
                ShareLink(item: exportURL) {
                    Label("导出全部记录", systemImage: "square.and.arrow.up")
                }
                .listRowBackground(Theme.tileFill)
            }
            Button {
                store.createBackupNow()
                Haptics.success()
            } label: {
                Label("立即备份一次", systemImage: "arrow.clockwise.icloud")
            }
            .listRowBackground(Theme.tileFill)
            NavigationLink {
                RecoveryView(embedded: true)
            } label: {
                HStack {
                    Label("备份与找回", systemImage: "externaldrive.badge.checkmark")
                    Spacer()
                    Text("\(store.backups.count) 份")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .listRowBackground(Theme.tileFill)
        } header: {
            Text("数据安全")
        } footer: {
            Text(lastBackupText)
        }
    }

    private var intelligenceSection: some View {
        Section {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "sparkles")
                    .foregroundStyle(Theme.mint)
                    .padding(.top, 2)
                Text(InsightEngine.availabilityText())
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(3)
            }
            .padding(.vertical, 2)
            .listRowBackground(Theme.tileFill)
        } header: {
            Text("智能")
        } footer: {
            Text("洞察只会把统计数字交给本机模型，不会发送你的原文。")
        }
    }

    private var aboutSection: some View {
        Section {
            HStack {
                Text("版本")
                Spacer()
                Text(appVersionText)
                    .foregroundStyle(Theme.textSecondary)
            }
            .listRowBackground(Theme.tileFill)
            HStack {
                Text("名称")
                Spacer()
                Text("心屿 HeartIsle")
                    .foregroundStyle(Theme.textSecondary)
            }
            .listRowBackground(Theme.tileFill)
        } header: {
            Text("关于")
        } footer: {
            Text("所有记录只保存在这台手机上。没有账号，也没有任何追踪。")
        }
    }

    private var avatarText: String {
        let name = store.state.profileName
        return name.isEmpty ? "心" : String(name.prefix(1))
    }

    private var appVersionText: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(version)（构建 \(build)）"
    }

    private var lastBackupText: String {
        if let last = store.state.lastBackupAt {
            return "上次备份：\(CN.monthDay.string(from: last)) \(CN.timeHM.string(from: last))。升级版本前也会自动备份。"
        }
        return "每次升级版本前会自动备份，平时每天也备份一次，最近保留 30 份。"
    }

    private func syncDrafts() {
        nameDraft = store.state.profileName
        var comps = DateComponents()
        comps.hour = store.state.settings.reminderHour
        comps.minute = store.state.settings.reminderMinute
        reminderTime = Calendar.current.date(from: comps) ?? Date()
        exportURL = store.exportDataURL()
    }

    private func handleReminderToggle(_ enabled: Bool) {
        if !enabled {
            store.setReminder(enabled: false,
                              hour: store.state.settings.reminderHour,
                              minute: store.state.settings.reminderMinute)
            NotificationScheduler.cancelDaily()
            return
        }
        Task {
            let granted = await NotificationScheduler.requestAuthorization()
            await MainActor.run {
                if granted {
                    let comps = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
                    let hour = comps.hour ?? 21
                    let minute = comps.minute ?? 0
                    store.setReminder(enabled: true, hour: hour, minute: minute)
                    NotificationScheduler.scheduleDaily(hour: hour, minute: minute)
                    Haptics.success()
                } else {
                    showDeniedAlert = true
                }
            }
        }
    }
}
