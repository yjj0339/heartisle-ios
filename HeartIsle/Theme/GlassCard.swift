import SwiftUI

struct GlassCard<Content: View>: View {
    var corner: CGFloat
    private let content: Content

    init(corner: CGFloat = 26, @ViewBuilder content: () -> Content) {
        self.corner = corner
        self.content = content()
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            content
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassEffect(.regular, in: .rect(cornerRadius: corner))
        } else {
            content
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background {
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: corner, style: .continuous)
                                .fill(Color.white.opacity(0.32))
                        }
                }
                .overlay {
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .strokeBorder(Theme.glassStroke, lineWidth: 1)
                }
                .shadow(color: Theme.ink.opacity(0.08), radius: 18, y: 10)
        }
    }
}

struct GlowButtonStyle: ButtonStyle {
    var tint: Color = Theme.mint
    var height: CGFloat = 54

    func makeBody(configuration: Configuration) -> some View {
        if #available(iOS 26.0, *) {
            configuration.label
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .glassEffect(.regular.tint(tint.opacity(0.62)).interactive(), in: .capsule)
                .opacity(configuration.isPressed ? 0.85 : 1)
        } else {
            configuration.label
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [tint.opacity(0.88), tint.opacity(0.66)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    Capsule().strokeBorder(Color.white.opacity(0.55), lineWidth: 1)
                }
                .shadow(color: tint.opacity(configuration.isPressed ? 0.12 : 0.28), radius: 16, y: 8)
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
                .opacity(configuration.isPressed ? 0.9 : 1)
                .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
        }
    }
}

struct SoftIconButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Theme.textPrimary)
            .frame(width: 38, height: 38)
            .background(Circle().fill(Color.white.opacity(configuration.isPressed ? 0.75 : 0.5)))
            .overlay(Circle().strokeBorder(Theme.glassStroke, lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
    }
}
