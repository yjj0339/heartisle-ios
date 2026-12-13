import SwiftUI

struct AuraOrb: View {
    let palette: [Color]
    var size: CGFloat = 200

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                Circle()
                    .fill((palette.first ?? .white).opacity(0.3))
                    .frame(width: size * 1.3, height: size * 1.3)
                    .blur(radius: 38)
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: orbPoints(t),
                    colors: padded(palette),
                    background: Color(hex: 0xFDFBF3),
                    smoothsColors: true
                )
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(
                    Circle().strokeBorder(Color.white.opacity(0.65), lineWidth: 1.5)
                )
                .shadow(color: (palette.first ?? .white).opacity(0.45), radius: 34, y: 14)
                SparkleOverlay(t: t)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .allowsHitTesting(false)
            }
        }
    }

    private func padded(_ colors: [Color]) -> [Color] {
        var out = colors
        while out.count < 9 {
            out.append(colors.last ?? Color(hex: 0xFDFBF3))
        }
        return Array(out.prefix(9))
    }

    private func orbPoints(_ t: Double) -> [SIMD2<Float>] {
        func jitter(_ phase: Double, amp: Double = 0.035) -> Float {
            Float(0.5 + amp * sin(t * 0.5 + phase))
        }
        return [
            SIMD2<Float>(0, 0), SIMD2<Float>(jitter(1.0), 0), SIMD2<Float>(1, 0),
            SIMD2<Float>(0, jitter(1.7)), SIMD2<Float>(jitter(0.3), jitter(2.0)), SIMD2<Float>(1, jitter(2.9)),
            SIMD2<Float>(0, 1), SIMD2<Float>(jitter(3.6), 1), SIMD2<Float>(1, 1)
        ]
    }
}

private struct SparkleOverlay: View {
    let t: Double

    private static let seeds: [AuroraStar] = AuroraStar.makeStars(count: 12, seed: 99)

    var body: some View {
        Canvas { context, size in
            for star in Self.seeds {
                let x = star.x * size.width
                let y = star.y * size.height
                let blink = 0.5 + 0.5 * sin(t * 0.8 * star.speed + star.phase)
                guard blink > 0.55 else { continue }
                let len = 2.0 + star.radius * 2
                var path = Path()
                path.move(to: CGPoint(x: x - len, y: y))
                path.addLine(to: CGPoint(x: x + len, y: y))
                path.move(to: CGPoint(x: x, y: y - len))
                path.addLine(to: CGPoint(x: x, y: y + len))
                context.stroke(path, with: .color(.white.opacity(0.5 * blink)), lineWidth: 0.8)
            }
        }
        .blendMode(.plusLighter)
    }
}
