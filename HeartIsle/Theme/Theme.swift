import SwiftUI

enum Theme {
    static let bg = Color(hex: 0x070A14)
    static let bgSoft = Color(hex: 0x0B1026)
    static let bgDeep = Color(hex: 0x04050A)
    static let mint = Color(hex: 0x6BE3C6)
    static let gold = Color(hex: 0xFFC46B)
    static let pink = Color(hex: 0xFF7EB6)
    static let violet = Color(hex: 0xB48CFF)
    static let indigo = Color(hex: 0x6B7BD6)
    static let slate = Color(hex: 0x8FA3C8)
    static let textPrimary = Color(hex: 0xF2F5FF)
    static let textSecondary = Color(hex: 0x9AA6C4)
    static let cardStroke = Color.white.opacity(0.10)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}

enum CN {
    static let weekdays = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]

    private static func formatter(_ format: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_Hans_CN")
        f.dateFormat = format
        return f
    }

    static let monthDay = formatter("M月d日")
    static let fullDate = formatter("yyyy年M月d日")
    static let monthTitle = formatter("yyyy年M月")
    static let timeHM = formatter("HH:mm")

    static func weekday(for date: Date) -> String {
        let idx = Calendar.current.component(.weekday, from: date) - 1
        return weekdays[max(0, min(6, idx))]
    }

    static func longDate(_ date: Date) -> String {
        "\(fullDate.string(from: date)) \(weekday(for: date))"
    }

    static func greeting(_ date: Date = Date()) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 5 { return "夜深了" }
        if hour < 8 { return "清晨好" }
        if hour < 11 { return "上午好" }
        if hour < 13 { return "中午好" }
        if hour < 18 { return "下午好" }
        if hour < 23 { return "晚上好" }
        return "夜深了"
    }
}
