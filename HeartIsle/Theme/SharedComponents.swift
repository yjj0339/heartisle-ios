import SwiftUI
import UIKit

enum Haptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }
}

struct TagChip: View {
    let text: String
    var isOn: Bool = false
    var tint: Color = Theme.mint

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundStyle(isOn ? Theme.ink : Theme.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Capsule().fill(isOn ? tint.opacity(0.32) : Theme.tileFill))
            .overlay(Capsule().strokeBorder(isOn ? tint.opacity(0.6) : Theme.tileStroke, lineWidth: 1))
    }
}

struct LevelDots: View {
    let level: Int
    var tint: Color = Theme.mint

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { index in
                Circle()
                    .fill(index <= level ? tint : Theme.ink.opacity(0.14))
                    .frame(width: 6, height: 6)
            }
        }
    }
}

struct MoodGlyph: View {
    let mood: Mood
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: Array(mood.palette.prefix(3)),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Image(systemName: mood.symbol)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(Theme.ink.opacity(0.82))
        }
        .frame(width: size, height: size)
        .overlay(Circle().strokeBorder(Color.white.opacity(0.75), lineWidth: 1.2))
        .shadow(color: mood.color.opacity(0.22), radius: 6, y: 3)
    }
}

struct MoodBadge: View {
    let mood: Mood

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: mood.symbol)
                .font(.system(size: 11, weight: .semibold))
            Text(mood.label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
        }
        .foregroundStyle(mood.color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(mood.color.opacity(0.14)))
    }
}

struct EmptyHint: View {
    let icon: String
    let title: String
    let text: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(Theme.slate)
            Text(title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Text(text)
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }
}

struct StatPill: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Text(label)
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.tileFill))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.tileStroke, lineWidth: 1))
    }
}

struct StreakBadge: View {
    let days: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.gold)
            Text(days > 0 ? "\(days) 天" : "从今天开始")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(days > 0 ? Theme.gold : Theme.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Theme.tileFill))
        .overlay(Capsule().strokeBorder(Theme.tileStroke, lineWidth: 1))
    }
}
