import Foundation

struct MoodEntry: Identifiable, Codable, Hashable {
    let id: UUID
    var createdAt: Date
    var mood: Mood
    var intensity: Int
    var note: String
    var tags: [String]

    init(id: UUID = UUID(), createdAt: Date = Date(), mood: Mood, intensity: Int = 3, note: String = "", tags: [String] = []) {
        self.id = id
        self.createdAt = createdAt
        self.mood = mood
        self.intensity = max(1, min(5, intensity))
        self.note = note
        self.tags = tags
    }
}

extension MoodEntry {
    enum CodingKeys: String, CodingKey {
        case id, createdAt, mood, intensity, note, tags
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        mood = try c.decodeIfPresent(Mood.self, forKey: .mood) ?? .calm
        intensity = max(1, min(5, try c.decodeIfPresent(Int.self, forKey: .intensity) ?? 3))
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
    }

    var displayTitle: String {
        let first = note.split(separator: "\n").first.map(String.init)?
            .trimmingCharacters(in: .whitespaces) ?? ""
        return first.isEmpty ? "只留下了心情" : first
    }

    var dayKey: String { MoodEntry.dayFormatter.string(from: createdAt) }

    static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}
