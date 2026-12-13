import Foundation
import Combine

enum StoreStatus: Equatable {
    case ready
    case recoveryNeeded(reason: String)
}

struct BackupInfo: Identifiable, Equatable {
    enum Kind: String {
        case preupgrade
        case auto
        case manual
        case restorepoint
        case rescue

        var note: String {
            switch self {
            case .preupgrade: return "升级前自动备份"
            case .auto: return "每日自动备份"
            case .manual: return "手动备份"
            case .restorepoint: return "恢复前安全副本"
            case .rescue: return "异常数据留存"
            }
        }
    }

    let id: String
    let url: URL
    let date: Date
    let byteSize: Int
    let entryCount: Int?
    let kind: Kind

    var note: String { kind.note }

    var sizeText: String {
        ByteCountFormatter.string(fromByteCount: Int64(byteSize), countStyle: .file)
    }
}

@MainActor
final class IslandStore: ObservableObject {
    @Published private(set) var state: AppState
    @Published private(set) var status: StoreStatus = .ready
    @Published private(set) var backups: [BackupInfo] = []
    @Published private(set) var exportRevision = 0
    @Published var lastError: String?

    let isDemo: Bool
    private let root: URL
    private let storeURL: URL
    private let backupsDir: URL
    private let appVersion: String

    init(demo: Bool = false, rootDirectory: URL? = nil) {
        self.isDemo = demo
        let fm = FileManager.default
        let base: URL
        if let rootDirectory {
            base = rootDirectory
        } else if demo {
            base = fm.temporaryDirectory.appendingPathComponent("HeartIsleDemo", isDirectory: true)
        } else {
            let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? fm.temporaryDirectory
            base = support.appendingPathComponent("HeartIsle", isDirectory: true)
        }
        root = base
        storeURL = base.appendingPathComponent("store.json")
        backupsDir = base.appendingPathComponent("Backups", isDirectory: true)
        appVersion = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0.0"
        state = AppState(lastSavedAppVersion: appVersion)

        if demo {
            try? fm.removeItem(at: base)
            try? fm.createDirectory(at: backupsDir, withIntermediateDirectories: true)
            state = DemoData.makeState(appVersion: appVersion)
            saveNow()
            writeDemoBackups()
        } else {
            try? fm.createDirectory(at: backupsDir, withIntermediateDirectories: true)
            loadFromDisk()
        }
        refreshBackups()
    }

    var stats: MoodStats {
        MoodStats(entries: state.entries)
    }

    var sortedEntries: [MoodEntry] {
        state.entries.sorted { $0.createdAt > $1.createdAt }
    }

    var todayEntries: [MoodEntry] {
        state.entries
            .filter { Calendar.current.isDateInToday($0.createdAt) }
            .sorted { $0.createdAt > $1.createdAt }
    }

    // MARK: - 保存

    private func saveNow() {
        state.lastSavedAppVersion = appVersion
        do {
            let data = try AppJSON.encoder.encode(state)
            try data.write(to: storeURL, options: .atomic)
            exportRevision += 1
        } catch {
            lastError = "保存没有成功：\(error.localizedDescription)"
        }
    }

    private func loadFromDisk() {
        let fm = FileManager.default
        guard fm.fileExists(atPath: storeURL.path) else {
            state = AppState(lastSavedAppVersion: appVersion)
            saveNow()
            return
        }
        do {
            let data = try Data(contentsOf: storeURL)
            var loaded = try AppJSON.decoder.decode(AppState.self, from: data)
            status = .ready
            let previousVersion = loaded.lastSavedAppVersion
            if !previousVersion.isEmpty && previousVersion != appVersion {
                writeSnapshot(kind: .preupgrade, rawData: data)
                loaded.lastSavedAppVersion = appVersion
                state = loaded
                saveNow()
            } else {
                state = loaded
                if previousVersion.isEmpty {
                    saveNow()
                }
            }
            autoSnapshotIfNeeded()
        } catch {
            state = AppState(lastSavedAppVersion: appVersion)
            status = .recoveryNeeded(reason: "数据文件读不出来。最可能是上次保存时被系统打断了。原文件没有被清空，可以从下面的备份里恢复，或者先导出一份原文件留底。")
        }
    }

    private func autoSnapshotIfNeeded() {
        guard !state.entries.isEmpty else { return }
        let now = Date()
        if let last = state.lastBackupAt, now.timeIntervalSince(last) < 24 * 3600 {
            return
        }
        writeSnapshot(kind: .auto)
        state.lastBackupAt = now
        saveNow()
    }

    // MARK: - 备份

    @discardableResult
    private func writeSnapshot(kind: BackupInfo.Kind, rawData: Data? = nil) -> URL? {
        let fm = FileManager.default
        let data: Data
        if let rawData {
            data = rawData
        } else {
            do {
                data = try AppJSON.encoder.encode(state)
            } catch {
                lastError = "备份失败：\(error.localizedDescription)"
                return nil
            }
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let stamp = formatter.string(from: Date())
        var filename = "backup-\(kind.rawValue)-\(stamp).json"
        var counter = 2
        while fm.fileExists(atPath: backupsDir.appendingPathComponent(filename).path) {
            filename = "backup-\(kind.rawValue)-\(stamp)-\(counter).json"
            counter += 1
        }
        let url = backupsDir.appendingPathComponent(filename)
        do {
            try fm.createDirectory(at: backupsDir, withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            pruneBackups()
            refreshBackups()
            return url
        } catch {
            lastError = "备份失败：\(error.localizedDescription)"
            return nil
        }
    }

    private func writeDemoBackups() {
        writeSnapshot(kind: .auto)
        writeSnapshot(kind: .manual)
        writeSnapshot(kind: .preupgrade)
    }

    private func pruneBackups() {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: backupsDir, includingPropertiesForKeys: nil) else { return }
        let backupFiles = files.filter { $0.lastPathComponent.hasPrefix("backup-") && $0.pathExtension == "json" }
        guard backupFiles.count > 30 else { return }
        let sorted = backupFiles.sorted { a, b in
            (BackupMetadata.parse(a)?.date ?? .distantPast) > (BackupMetadata.parse(b)?.date ?? .distantPast)
        }
        for url in sorted.dropFirst(30) {
            try? fm.removeItem(at: url)
        }
    }

    func refreshBackups() {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: backupsDir, includingPropertiesForKeys: [.fileSizeKey]) else {
            backups = []
            return
        }
        let parsed: [BackupInfo] = files.compactMap { url in
            guard url.lastPathComponent.hasPrefix("backup-"), url.pathExtension == "json" else { return nil }
            guard let meta = BackupMetadata.parse(url) else { return nil }
            let values = try? url.resourceValues(forKeys: [.fileSizeKey])
            let size = values?.fileSize ?? 0
            let count = (try? Data(contentsOf: url))
                .flatMap { try? AppJSON.decoder.decode(AppState.self, from: $0) }?
                .entries.count
            return BackupInfo(id: url.lastPathComponent,
                              url: url,
                              date: meta.date,
                              byteSize: size,
                              entryCount: count,
                              kind: meta.kind)
        }
        backups = parsed.sorted { $0.date > $1.date }
    }

    private struct BackupMetadata {
        let kind: BackupInfo.Kind
        let date: Date

        static func parse(_ url: URL) -> BackupMetadata? {
            let name = url.deletingPathExtension().lastPathComponent
            let parts = name.split(separator: "-")
            guard parts.count >= 4, parts[0] == "backup" else { return nil }
            guard let kind = BackupInfo.Kind(rawValue: String(parts[1])) else { return nil }
            let stamp = String(parts[2]) + "-" + String(parts[3])
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyyMMdd-HHmmss"
            guard let date = formatter.date(from: stamp) else { return nil }
            return BackupMetadata(kind: kind, date: date)
        }
    }

    // MARK: - 恢复

    func restore(from backup: BackupInfo) throws {
        let data = try Data(contentsOf: backup.url)
        var restored = try AppJSON.decoder.decode(AppState.self, from: data)
        if case .recoveryNeeded = status, let damaged = try? Data(contentsOf: storeURL) {
            writeSnapshot(kind: .rescue, rawData: damaged)
        }
        writeSnapshot(kind: .restorepoint)
        restored.lastSavedAppVersion = appVersion
        state = restored
        status = .ready
        saveNow()
        refreshBackups()
    }

    func startEmptyArchive() {
        if let data = try? Data(contentsOf: storeURL) {
            writeSnapshot(kind: .rescue, rawData: data)
        }
        state = AppState(lastSavedAppVersion: appVersion)
        state.settings.onboarded = true
        status = .ready
        saveNow()
        refreshBackups()
    }

    func reloadFromDisk() {
        loadFromDisk()
        refreshBackups()
    }

    // MARK: - 导出

    func exportDataURL() -> URL? {
        do {
            let data = try AppJSON.encoder.encode(state)
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyyMMdd-HHmm"
            let name = "心屿记录-\(formatter.string(from: Date())).json"
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            lastError = "导出失败：\(error.localizedDescription)"
            return nil
        }
    }

    func exportDamagedFileURL() -> URL? {
        let fm = FileManager.default
        guard fm.fileExists(atPath: storeURL.path) else { return nil }
        return storeURL
    }

    // MARK: - 变更

    func addEntry(mood: Mood, intensity: Int, note: String, tags: [String]) {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let entry = MoodEntry(mood: mood, intensity: intensity, note: trimmed, tags: tags)
        state.entries.append(entry)
        saveNow()
    }

    func addEntry(mood: Mood, intensity: Int, note: String, tags: [String], date: Date) {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let entry = MoodEntry(createdAt: date, mood: mood, intensity: intensity, note: trimmed, tags: tags)
        state.entries.append(entry)
        saveNow()
    }

    func updateEntry(_ entry: MoodEntry) {
        guard let index = state.entries.firstIndex(where: { $0.id == entry.id }) else { return }
        state.entries[index] = entry
        saveNow()
    }

    func deleteEntry(id: UUID) {
        state.entries.removeAll { $0.id == id }
        saveNow()
    }

    func completeOnboarding(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            state.profileName = trimmed
        }
        state.settings.onboarded = true
        saveNow()
    }

    func setProfileName(_ name: String) {
        state.profileName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        saveNow()
    }

    func setReminder(enabled: Bool, hour: Int, minute: Int) {
        state.settings.reminderEnabled = enabled
        state.settings.reminderHour = hour
        state.settings.reminderMinute = minute
        saveNow()
    }

    func createBackupNow() {
        writeSnapshot(kind: .manual)
        state.lastBackupAt = Date()
        saveNow()
    }

    func markAchievementsSeen(_ ids: [String]) {
        let existing = Set(state.seenAchievements)
        let added = ids.filter { !existing.contains($0) }
        guard !added.isEmpty else { return }
        state.seenAchievements.append(contentsOf: added)
        saveNow()
    }
}
