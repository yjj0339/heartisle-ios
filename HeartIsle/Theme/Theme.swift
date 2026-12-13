import SwiftUI

enum Theme {
    static let bg = Color(hex: 0xEDF1F8)
    static let bgSoft = Color(hex: 0xF8FAFD)
    static let bgDeep = Color(hex: 0xE2E8F3)
    static let mint = Color(hex: 0x1FB69B)
    static let gold = Color(hex: 0xE0913A)
    static let pink = Color(hex: 0xEE6BA2)
    static let violet = Color(hex: 0x8A67E6)
    static let indigo = Color(hex: 0x5668C0)
    static let slate = Color(hex: 0x6E80A0)
    static let textPrimary = Color(hex: 0x1C2537)
    static let textSecondary = Color(hex: 0x5E6E88)
    static let ink = Color(hex: 0x101A2E)
    static let tileFill = Color.white.opacity(0.55)
    static let tileStroke = Color(hex: 0x1C2537).opacity(0.07)
    static let glassStroke = Color.white.opacity(0.65)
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
