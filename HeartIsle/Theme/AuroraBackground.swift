import SwiftUI

struct AuroraBackground: View {
    var intensity: Double = 1

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 12.0, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                ZStack {
                    LinearGradient(
                        colors: [Theme.bgSoft, Theme.bg, Theme.bgDeep],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    glow(color: Theme.mint, opacity: 0.18 * intensity, t: t, phase: 0, size: geo.size)
                    glow(color: Theme.pink, opacity: 0.13 * intensity, t: t, phase: 2.1, size: geo.size)
                    glow(color: Theme.gold, opacity: 0.14 * intensity, t: t, phase: 4.2, size: geo.size)
                    DustCanvas(t: t)
                        .opacity(0.8)
                    RadialGradient(
                        colors: [Color.white.opacity(0.42), Color.clear],
                        center: .top,
                        startRadius: 0,
                        endRadius: geo.size.width * 0.9
                    )
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func glow(color: Color, opacity: Double, t: Double, phase: Double, size: CGSize) -> some View {
        let x = size.width * (0.5 + 0.3 * sin(t * 0.06 + phase))
        let y = size.height * (0.32 + 0.18 * cos(t * 0.05 + phase))
        return RadialGradient(
            colors: [color.opacity(opacity), Color.clear],
            center: .center,
            startRadius: 0,
            endRadius: size.width * 0.62
        )
        .frame(width: size.width * 1.3, height: size.width * 1.3)
        .position(x: x, y: y)
        .blur(radius: 42)
    }
}

private struct DustCanvas: View {
    let t: Double

    private static let dust: [AuroraStar] = AuroraStar.makeStars(count: 90, seed: 77)

    var body: some View {
        Canvas { context, size in
            for star in Self.dust {
                let x = star.x * size.width
                let y = star.y * size.height
                let twinkle = 0.5 + 0.5 * sin(t * star.speed + star.phase)
                let alpha = star.baseAlpha * (0.3 + 0.5 * twinkle)
                let rect = CGRect(x: x - star.radius, y: y - star.radius,
                                  width: star.radius * 2, height: star.radius * 2)
                context.fill(Path(ellipseIn: rect), with: .color(Theme.ink.opacity(alpha * 0.16)))
            }
        }
    }
}

struct AuroraStar {
    let x: Double
    let y: Double
    let radius: Double
    let baseAlpha: Double
    let speed: Double
    let phase: Double

    static func makeStars(count: Int, seed: UInt64) -> [AuroraStar] {
        var rng = SeededGenerator(seed: seed)
        return (0..<count).map { _ in
            AuroraStar(
                x: Double.random(in: 0...1, using: &rng),
                y: Double.random(in: 0...1, using: &rng),
                radius: Double.random(in: 0.4...1.5, using: &rng),
                baseAlpha: Double.random(in: 0.25...0.8, using: &rng),
                speed: Double.random(in: 0.4...1.6, using: &rng),
                phase: Double.random(in: 0...(2 * Double.pi), using: &rng)
            )
        }
    }
}
