import SwiftUI

enum Mood: String, Codable, CaseIterable, Identifiable, Equatable {
    case joy
    case calm
    case energy
    case tired
    case low
    case anxious

    var id: String { rawValue }

    var label: String {
        switch self {
        case .joy: return "开心"
        case .calm: return "平静"
        case .energy: return "有能量"
        case .tired: return "疲惫"
        case .low: return "低落"
        case .anxious: return "焦虑"
        }
    }

    var symbol: String {
        switch self {
        case .joy: return "sun.max.fill"
        case .calm: return "water.waves"
        case .energy: return "bolt.fill"
        case .tired: return "moon.zzz.fill"
        case .low: return "cloud.drizzle.fill"
        case .anxious: return "wind"
        }
    }

    var color: Color {
        switch self {
        case .joy: return Theme.gold
        case .calm: return Theme.mint
        case .energy: return Theme.pink
        case .tired: return Theme.slate
        case .low: return Theme.indigo
        case .anxious: return Theme.violet
        }
    }

    var score: Double {
        switch self {
        case .joy: return 5.0
        case .calm: return 4.2
        case .energy: return 4.0
        case .tired: return 2.6
        case .low: return 1.8
        case .anxious: return 2.2
        }
    }

    var poem: String {
        switch self {
        case .joy: return "把这一刻的光，收进口袋"
        case .calm: return "风平浪静，也很好"
        case .energy: return "今天，想跑起来"
        case .tired: return "累了就靠岸，岛上留着灯"
        case .low: return "小雨也可以落在岛上"
        case .anxious: return "慢慢呼吸，潮水会退"
        }
    }

    var palette: [Color] {
        switch self {
        case .joy:
            return [Color(hex: 0xFFE3A3), Color(hex: 0xFFC46B), Color(hex: 0xFF9F5A),
                    Color(hex: 0x8A5A2B), Color(hex: 0xFFF1CF), Color(hex: 0xFFB45E),
                    Color(hex: 0x3A2A18), Color(hex: 0xFFD98A), Color(hex: 0xE08A3C)]
        case .calm:
            return [Color(hex: 0xB9FFF0), Color(hex: 0x6BE3C6), Color(hex: 0x2FA98E),
                    Color(hex: 0x14524A), Color(hex: 0xE4FFF8), Color(hex: 0x53D6B6),
                    Color(hex: 0x0B2A26), Color(hex: 0x8FF2DA), Color(hex: 0x1F7A68)]
        case .energy:
            return [Color(hex: 0xFFD1E3), Color(hex: 0xFF7EB6), Color(hex: 0xF0599A),
                    Color(hex: 0x7A2B4E), Color(hex: 0xFFE9F1), Color(hex: 0xFF9FC8),
                    Color(hex: 0x3A1327), Color(hex: 0xFFB6D4), Color(hex: 0xD94B88)]
        case .tired:
            return [Color(hex: 0xD7E1F5), Color(hex: 0x8FA3C8), Color(hex: 0x5C6E96),
                    Color(hex: 0x2C3654), Color(hex: 0xEEF2FB), Color(hex: 0xA7B8DA),
                    Color(hex: 0x131A2E), Color(hex: 0xC2CFE8), Color(hex: 0x44547A)]
        case .low:
            return [Color(hex: 0xC3CDFF), Color(hex: 0x6B7BD6), Color(hex: 0x4656A8),
                    Color(hex: 0x232C5C), Color(hex: 0xE2E7FF), Color(hex: 0x8996E8),
                    Color(hex: 0x11162E), Color(hex: 0xAFBAF2), Color(hex: 0x36438A)]
        case .anxious:
            return [Color(hex: 0xE3D4FF), Color(hex: 0xB48CFF), Color(hex: 0x8A5CE0),
                    Color(hex: 0x452A78), Color(hex: 0xF1E9FF), Color(hex: 0xC9AEFF),
                    Color(hex: 0x1E1236), Color(hex: 0xD6C0FF), Color(hex: 0x6C3FBF)]
        }
    }

    var insightLine: String {
        switch self {
        case .joy: return "今天的你，正在发光"
        case .calm: return "平静是一种很稳的力量"
        case .energy: return "这股劲头，记得留给喜欢的事"
        case .tired: return "累了就休息，岛上的灯一直亮着"
        case .low: return "低落的日子，也值得被好好写下来"
        case .anxious: return "把担心写下来，它会小一点"
        }
    }
}
