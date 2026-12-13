import Foundation

struct Settings: Codable, Equatable {
    var onboarded: Bool
    var reminderEnabled: Bool
    var reminderHour: Int
    var reminderMinute: Int

    init(onboarded: Bool = false, reminderEnabled: Bool = false, reminderHour: Int = 21, reminderMinute: Int = 0) {
        self.onboarded = onboarded
        self.reminderEnabled = reminderEnabled
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
    }
}

extension Settings {
    enum CodingKeys: String, CodingKey {
        case onboarded, reminderEnabled, reminderHour, reminderMinute
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        onboarded = try c.decodeIfPresent(Bool.self, forKey: .onboarded) ?? false
        reminderEnabled = try c.decodeIfPresent(Bool.self, forKey: .reminderEnabled) ?? false
        reminderHour = try c.decodeIfPresent(Int.self, forKey: .reminderHour) ?? 21
        reminderMinute = try c.decodeIfPresent(Int.self, forKey: .reminderMinute) ?? 0
    }
}

struct AppState: Codable {
    var schemaVersion: Int
    var lastSavedAppVersion: String
    var profileName: String
    var entries: [MoodEntry]
    var settings: Settings
    var lastBackupAt: Date?
    var seenAchievements: [String]

    init(schemaVersion: Int = 1,
         lastSavedAppVersion: String = "",
         profileName: String = "",
         entries: [MoodEntry] = [],
         settings: Settings = Settings(),
         lastBackupAt: Date? = nil,
         seenAchievements: [String] = []) {
        self.schemaVersion = schemaVersion
        self.lastSavedAppVersion = lastSavedAppVersion
        self.profileName = profileName
        self.entries = entries
        self.settings = settings
        self.lastBackupAt = lastBackupAt
        self.seenAchievements = seenAchievements
    }
}

extension AppState {
    enum CodingKeys: String, CodingKey {
        case schemaVersion, lastSavedAppVersion, profileName, entries, settings, lastBackupAt, seenAchievements
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try c.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        lastSavedAppVersion = try c.decodeIfPresent(String.self, forKey: .lastSavedAppVersion) ?? ""
        profileName = try c.decodeIfPresent(String.self, forKey: .profileName) ?? ""
        entries = try c.decodeIfPresent([MoodEntry].self, forKey: .entries) ?? []
        settings = try c.decodeIfPresent(Settings.self, forKey: .settings) ?? Settings()
        lastBackupAt = try c.decodeIfPresent(Date.self, forKey: .lastBackupAt)
        seenAchievements = try c.decodeIfPresent([String].self, forKey: .seenAchievements) ?? []
    }
}

enum AppJSON {
    static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()

    static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
}
