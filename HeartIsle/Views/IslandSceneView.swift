import SwiftUI

struct IslandSceneView: View {
    let state: IslandState
    var height: CGFloat = 220
    var showBadge: Bool = true

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { ctx, size in
                    drawScene(ctx: ctx, size: size, t: t)
                }
            }
            if showBadge {
                badge.padding(12)
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var badge: some View {
        HStack(spacing: 5) {
            Image(systemName: badgeSymbol)
                .font(.system(size: 10))
            Text("Lv.\(state.level) · \(badgeLabel)")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
        }
        .foregroundStyle(Theme.textPrimary.opacity(0.8))
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Capsule().fill(.ultraThinMaterial))
    }

    private var badgeSymbol: String {
        switch state.phase {
        case .dawn: return "sunrise.fill"
        case .dusk: return "sunset.fill"
        case .night: return "moon.stars.fill"
        case .day: return state.weather.symbol
        }
    }

    private var badgeLabel: String {
        state.phase == .day ? state.weather.label : state.phase.label
    }

    // MARK: - Scene

    private func drawScene(ctx: GraphicsContext, size: CGSize, t: TimeInterval) {
        let seaLine = size.height * 0.62
        drawSky(ctx: ctx, size: size, seaLine: seaLine)
        drawAurora(ctx: ctx, size: size, t: t)
        drawStars(ctx: ctx, size: size, seaLine: seaLine)
        drawShootingStar(ctx: ctx, size: size, t: t)
        drawSunMoon(ctx: ctx, size: size)
        drawClouds(ctx: ctx, size: size, t: t)
        drawSea(ctx: ctx, size: size, seaLine: seaLine)
        drawIsland(ctx: ctx, size: size, seaLine: seaLine)
        drawTrees(ctx: ctx, size: size, seaLine: seaLine)
        drawCompanion(ctx: ctx, size: size, seaLine: seaLine, t: t)
        drawFireflies(ctx: ctx, size: size, seaLine: seaLine, t: t)
        drawLanterns(ctx: ctx, size: size, seaLine: seaLine, t: t)
        drawLighthouse(ctx: ctx, size: size, seaLine: seaLine, t: t)
        drawBoat(ctx: ctx, size: size, seaLine: seaLine, t: t)
        drawWaves(ctx: ctx, size: size, seaLine: seaLine, t: t)
    }

    // MARK: - Sky

    private func drawSky(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat) {
        let colors: [Color]
        switch state.phase {
        case .dawn:
            colors = [Color(hex: 0xFDF7EE), Color(hex: 0xFAE9E2)]
        case .dusk:
            colors = [Color(hex: 0xF9EDE4), Color(hex: 0xEDE3F2)]
        case .night:
            colors = [Color(hex: 0xE9E9F8), Color(hex: 0xDFDAF0)]
        case .day:
            switch state.weather {
            case .sunny:       colors = [Color(hex: 0xF8FAFD), Color(hex: 0xFDF8E8)]
            case .cloudy:      colors = [Color(hex: 0xF2F5FA), Color(hex: 0xE8ECF4)]
            case .drizzle:     colors = [Color(hex: 0xEEF2F8), Color(hex: 0xE6EAF4)]
            case .starryNight: colors = [Color(hex: 0xE8EEF8), Color(hex: 0xE6DFF6)]
            }
        }
        ctx.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: seaLine)),
                 with: .linearGradient(Gradient(colors: colors),
                                       startPoint: .zero,
                                       endPoint: CGPoint(x: 0, y: seaLine)))
    }

    private func drawSunMoon(ctx: GraphicsContext, size: CGSize) {
        let cx = size.width * 0.84
        switch state.phase {
        case .night:
            let cy = size.height * 0.16
            ctx.drawLayer { layer in
                layer.addFilter(.blur(radius: 6))
                layer.fill(Circle().path(in: CGRect(x: cx - 13, y: cy - 13, width: 26, height: 26)),
                           with: .color(Color.white.opacity(0.22)))
            }
            ctx.fill(Circle().path(in: CGRect(x: cx - 9, y: cy - 9, width: 18, height: 18)),
                     with: .color(Color(hex: 0xEFEFF6)))
            ctx.stroke(Circle().path(in: CGRect(x: cx - 9, y: cy - 9, width: 18, height: 18)),
                       with: .color(Color.white.opacity(0.7)), lineWidth: 0.8)
        case .dawn:
            let cy = size.height * 0.26
            ctx.drawLayer { layer in
                layer.addFilter(.blur(radius: 9))
                layer.fill(Circle().path(in: CGRect(x: cx - 14, y: cy - 14, width: 28, height: 28)),
                           with: .color(Color(hex: 0xFFD9A0).opacity(0.35)))
            }
            ctx.fill(Circle().path(in: CGRect(x: cx - 8, y: cy - 8, width: 16, height: 16)),
                     with: .color(Color(hex: 0xFFE3B0)))
        case .dusk:
            let cy = size.height * 0.30
            ctx.drawLayer { layer in
                layer.addFilter(.blur(radius: 10))
                layer.fill(Circle().path(in: CGRect(x: cx - 15, y: cy - 15, width: 30, height: 30)),
                           with: .color(Color(hex: 0xF4A76A).opacity(0.38)))
            }
            ctx.fill(Circle().path(in: CGRect(x: cx - 9, y: cy - 9, width: 18, height: 18)),
                     with: .color(Color(hex: 0xF2B27A)))
        case .day:
            let cy = size.height * 0.18
            switch state.weather {
            case .sunny:
                ctx.drawLayer { layer in
                    layer.addFilter(.blur(radius: 8))
                    layer.fill(Circle().path(in: CGRect(x: cx - 14, y: cy - 14, width: 28, height: 28)),
                               with: .color(Color(hex: 0xFFD54F).opacity(0.28)))
                }
                ctx.fill(Circle().path(in: CGRect(x: cx - 11, y: cy - 11, width: 22, height: 22)),
                         with: .color(Color(hex: 0xFFD54F)))
            case .cloudy, .drizzle:
                ctx.fill(Circle().path(in: CGRect(x: cx - 9, y: cy - 9, width: 18, height: 18)),
                         with: .color(Color(hex: 0xFFE082).opacity(0.42)))
            case .starryNight:
                ctx.drawLayer { layer in
                    layer.addFilter(.blur(radius: 6))
                    layer.fill(Circle().path(in: CGRect(x: cx - 12, y: cy - 12, width: 24, height: 24)),
                               with: .color(Color.white.opacity(0.18)))
                }
                ctx.fill(Circle().path(in: CGRect(x: cx - 9, y: cy - 9, width: 18, height: 18)),
                         with: .color(Color(hex: 0xE8EAF0)))
            }
        }
    }

    private func drawClouds(ctx: GraphicsContext, size: CGSize, t: TimeInterval) {
        let alpha: Double = (state.weather == .cloudy || state.weather == .drizzle) ? 0.48 : 0.26
        let positions: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (0.22, 0.10, 65, 18), (0.55, 0.06, 50, 14), (0.78, 0.14, 55, 16),
        ]
        for (i, (px, py, cw, ch)) in positions.enumerated() {
            let drift = sin(CGFloat(t * 0.15 + Double(i) * 2.1)) * 8
            let cx = size.width * px + drift
            let cy = size.height * py
            ctx.fill(Ellipse().path(in: CGRect(x: cx - cw / 2, y: cy - ch / 2, width: cw, height: ch)),
                     with: .color(Color.white.opacity(alpha)))
        }
    }

    private func drawStars(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat) {
        let count: Int
        switch state.phase {
        case .night: count = 16
        case .dusk: count = 6
        case .dawn: count = 3
        case .day: count = state.weather == .starryNight ? 14 : state.starCount
        }
        guard count > 0 else { return }
        var rng = SeededGenerator(seed: 42)
        for _ in 0..<count {
            let u = Double(rng.next()) / Double(UInt64.max)
            let v = Double(rng.next()) / Double(UInt64.max)
            let sx = CGFloat(u) * size.width
            let sy = CGFloat(v) * seaLine * 0.65
            let sr: CGFloat = 1.0 + CGFloat(rng.next() % 3) * 0.4
            ctx.fill(Circle().path(in: CGRect(x: sx - sr, y: sy - sr, width: sr * 2, height: sr * 2)),
                     with: .color(Color(hex: 0xFFD54F).opacity(state.phase == .night ? 0.75 : 0.6)))
        }
    }

    private func drawShootingStar(ctx: GraphicsContext, size: CGSize, t: TimeInterval) {
        guard state.phase == .night else { return }
        let cycle = CGFloat(t.truncatingRemainder(dividingBy: 9))
        guard cycle < 0.8 else { return }
        let progress = cycle / 0.8
        let x = size.width * 0.78 - progress * size.width * 0.38
        let y = size.height * 0.08 + progress * size.height * 0.14
        var streak = Path()
        streak.move(to: CGPoint(x: x, y: y))
        streak.addLine(to: CGPoint(x: x + 28, y: y - 11))
        ctx.stroke(streak,
                   with: .linearGradient(Gradient(colors: [Color.white.opacity(0), Color.white.opacity(0.85)]),
                                         startPoint: CGPoint(x: x, y: y),
                                         endPoint: CGPoint(x: x + 28, y: y - 11)),
                   style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
    }

    private func drawFireflies(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat, t: TimeInterval) {
        guard state.phase == .night || state.phase == .dusk else { return }
        var rng = SeededGenerator(seed: 11)
        for i in 0..<7 {
            let u = Double(rng.next()) / Double(UInt64.max)
            let v = Double(rng.next()) / Double(UInt64.max)
            let fx = size.width * (0.28 + 0.44 * CGFloat(u))
            let fy = seaLine - size.height * (0.05 + 0.14 * CGFloat(v))
                + sin(CGFloat(t * 0.6) + CGFloat(i) * 1.7) * 2.2
            let pulse = 0.35 + 0.65 * abs(sin(CGFloat(t * 0.9) + Double(i) * 1.3))
            ctx.drawLayer { layer in
                layer.addFilter(.blur(radius: 3))
                layer.fill(Circle().path(in: CGRect(x: fx - 3.5, y: fy - 3.5, width: 7, height: 7)),
                           with: .color(Color(hex: 0xE8D06A).opacity(0.35 * pulse)))
            }
            ctx.fill(Circle().path(in: CGRect(x: fx - 1.4, y: fy - 1.4, width: 2.8, height: 2.8)),
                     with: .color(Color(hex: 0xE8D06A).opacity(0.85 * pulse)))
        }
    }

    private func drawAurora(ctx: GraphicsContext, size: CGSize, t: TimeInterval) {
        guard state.auroraIntensity > 0.15 else { return }
        let colors: [Color] = [
            Theme.mint.opacity(0.16 * state.auroraIntensity),
            Theme.violet.opacity(0.12 * state.auroraIntensity),
            Theme.pink.opacity(0.09 * state.auroraIntensity),
        ]
        ctx.drawLayer { layer in
            layer.addFilter(.blur(radius: 10))
            for (i, color) in colors.enumerated() {
                let yBase = size.height * 0.06 + CGFloat(i) * 9
                var path = Path()
                path.move(to: CGPoint(x: size.width * 0.08, y: yBase))
                for x in stride(from: size.width * 0.08, through: size.width * 0.92, by: 4) {
                    let y = yBase + sin(CGFloat(x / size.width * .pi * 2 + t * 0.25 + Double(i) * 0.7)) * 7
                    path.addLine(to: CGPoint(x: x, y: y))
                }
                layer.stroke(path, with: .color(color), lineWidth: 5)
            }
        }
    }

    // MARK: - Sea

    private func drawSea(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat) {
        let seaRect = CGRect(x: 0, y: seaLine, width: size.width, height: size.height - seaLine)
        ctx.fill(Path(seaRect), with: .linearGradient(
            Gradient(colors: [Color(hex: 0xD6E8ED), Color(hex: 0xB8D4DE)]),
            startPoint: CGPoint(x: 0, y: seaLine),
            endPoint: CGPoint(x: 0, y: size.height)))
    }

    private func drawWaves(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat, t: TimeInterval) {
        for i in 0..<3 {
            let yBase = seaLine + CGFloat(i) * 10 + 4
            let amp: CGFloat = 3 + CGFloat(i) * 1.5
            let speed: Double = 0.5 + Double(i) * 0.2
            var path = Path()
            path.move(to: CGPoint(x: 0, y: yBase))
            for x in stride(from: 0, through: size.width, by: 3) {
                let y = yBase + amp * sin(CGFloat(t * speed) + x * 0.02 + CGFloat(i) * 1.2)
                path.addLine(to: CGPoint(x: x, y: y))
            }
            ctx.stroke(path, with: .color(Color.white.opacity(0.22 - Double(i) * 0.05)), lineWidth: 1.2)
        }
    }

    // MARK: - Island

    private func drawIsland(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat) {
        let cx = size.width * 0.5
        let moundW = size.width * 0.52
        let moundH = size.height * 0.28
        let moundRect = CGRect(x: cx - moundW / 2, y: seaLine - moundH * 0.5,
                                width: moundW, height: moundH)
        ctx.fill(Ellipse().path(in: moundRect), with: .color(Color(hex: 0xF2E3C2)))
        let grassRect = CGRect(x: moundRect.minX + moundW * 0.08,
                                y: moundRect.minY - moundH * 0.04,
                                width: moundW * 0.84,
                                height: moundH * 0.52)
        ctx.fill(Ellipse().path(in: grassRect), with: .color(Theme.mint.opacity(0.26)))
    }

    private func drawTrees(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat) {
        var rng = SeededGenerator(seed: UInt64(state.level * 7919 + 1))
        let canopyColors: [Color] = [
            Theme.mint.opacity(0.62), Theme.mint.opacity(0.48),
            Color(hex: 0x5BAF6A).opacity(0.52), Color(hex: 0x7BC67E).opacity(0.58),
        ]
        for i in 0..<state.treeCount {
            let u = Double(rng.next()) / Double(UInt64.max)
            let v = Double(rng.next()) / Double(UInt64.max)
            let tx = size.width * 0.30 + CGFloat(u) * size.width * 0.40
            let ty = seaLine - size.height * 0.10 - CGFloat(v) * size.height * 0.06
            let trunkH: CGFloat = 16 + CGFloat(i % 3) * 5
            let canopyR: CGFloat = 5 + CGFloat(i % 4) * 1.5
            ctx.stroke(Path { p in
                p.move(to: CGPoint(x: tx, y: ty))
                p.addLine(to: CGPoint(x: tx, y: ty - trunkH))
            }, with: .color(Color(hex: 0x8B6F47)), lineWidth: 2.5)
            ctx.fill(Circle().path(in: CGRect(x: tx - canopyR, y: ty - trunkH - canopyR,
                                               width: canopyR * 2, height: canopyR * 2)),
                     with: .color(canopyColors[i % canopyColors.count]))
        }
    }

    private func drawCompanion(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat, t: TimeInterval) {
        let bob = sin(CGFloat(t * 1.8)) * 1.6
        let cx = size.width * 0.40
        let cy = seaLine - size.height * 0.13 + bob
        let bodyW: CGFloat = 22
        let bodyH: CGFloat = 19

        ctx.fill(Ellipse().path(in: CGRect(x: cx - 10, y: cy + bodyH / 2 + 1, width: 20, height: 4)),
                 with: .color(Theme.ink.opacity(0.07)))

        let tint: Color
        switch state.expression {
        case .happy, .spark: tint = Color(hex: 0xFFF3D6)
        case .calm: tint = Color(hex: 0xF2FBF7)
        case .sleepy: tint = Color(hex: 0xF4F2FA)
        case .low: tint = Color(hex: 0xF0F3F8)
        case .uneasy: tint = Color(hex: 0xFDF1F4)
        }
        let bodyRect = CGRect(x: cx - bodyW / 2, y: cy - bodyH / 2, width: bodyW, height: bodyH)
        ctx.fill(Ellipse().path(in: bodyRect), with: .color(tint))
        ctx.stroke(Ellipse().path(in: bodyRect), with: .color(Theme.ink.opacity(0.12)), lineWidth: 1)

        var tuft = Path()
        tuft.move(to: CGPoint(x: cx, y: cy - bodyH / 2 + 1))
        tuft.addQuadCurve(to: CGPoint(x: cx + 4, y: cy - bodyH / 2 - 5),
                          control: CGPoint(x: cx + 1, y: cy - bodyH / 2 - 4))
        ctx.stroke(tuft, with: .color(Theme.ink.opacity(0.22)), lineWidth: 1.6)

        var beak = Path()
        beak.move(to: CGPoint(x: cx + 2, y: cy + 1))
        beak.addLine(to: CGPoint(x: cx + 8, y: cy + 3))
        beak.addLine(to: CGPoint(x: cx + 2, y: cy + 5))
        beak.closeSubpath()
        ctx.fill(beak, with: .color(Theme.gold))

        let eyeL = CGPoint(x: cx - 4, y: cy - 2)
        let eyeR = CGPoint(x: cx + 3, y: cy - 2)
        switch state.expression {
        case .happy, .spark:
            for e in [eyeL, eyeR] {
                var arc = Path()
                arc.move(to: CGPoint(x: e.x - 2, y: e.y + 1))
                arc.addQuadCurve(to: CGPoint(x: e.x + 2, y: e.y + 1), control: CGPoint(x: e.x, y: e.y - 2.5))
                ctx.stroke(arc, with: .color(Theme.ink.opacity(0.7)), lineWidth: 1.4)
            }
        case .calm:
            for e in [eyeL, eyeR] {
                ctx.fill(Circle().path(in: CGRect(x: e.x - 1.2, y: e.y - 1.2, width: 2.4, height: 2.4)),
                         with: .color(Theme.ink.opacity(0.72)))
            }
        case .sleepy:
            for e in [eyeL, eyeR] {
                var line = Path()
                line.move(to: CGPoint(x: e.x - 2, y: e.y))
                line.addLine(to: CGPoint(x: e.x + 2, y: e.y))
                ctx.stroke(line, with: .color(Theme.ink.opacity(0.55)), lineWidth: 1.4)
            }
            ctx.draw(Text("z").font(.system(size: 8, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.textSecondary.opacity(0.6)),
                     at: CGPoint(x: cx + 14, y: cy - 13))
        case .low:
            for e in [eyeL, eyeR] {
                var droop = Path()
                droop.move(to: CGPoint(x: e.x - 2, y: e.y - 1))
                droop.addQuadCurve(to: CGPoint(x: e.x + 2, y: e.y - 1), control: CGPoint(x: e.x, y: e.y + 1.5))
                ctx.stroke(droop, with: .color(Theme.ink.opacity(0.6)), lineWidth: 1.4)
            }
        case .uneasy:
            for e in [eyeL, eyeR] {
                let r: CGFloat = 2.4
                ctx.fill(Circle().path(in: CGRect(x: e.x - r, y: e.y - r, width: r * 2, height: r * 2)),
                         with: .color(Color.white))
                ctx.stroke(Circle().path(in: CGRect(x: e.x - r, y: e.y - r, width: r * 2, height: r * 2)),
                           with: .color(Theme.ink.opacity(0.5)), lineWidth: 0.8)
                ctx.fill(Circle().path(in: CGRect(x: e.x - 1, y: e.y - 1, width: 2, height: 2)),
                         with: .color(Theme.ink.opacity(0.8)))
            }
        }
    }

    private func drawLanterns(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat, t: TimeInterval) {
        guard state.lanternCount > 0 else { return }
        for i in 0..<state.lanternCount {
            let angle = CGFloat(i) / CGFloat(max(state.lanternCount, 1)) * .pi * 0.8 + .pi * 0.1
            let lx = size.width * 0.5 + cos(angle) * size.width * 0.24
            let ly = seaLine - sin(angle) * size.height * 0.04 - 2
            let pulse = 0.6 + 0.4 * sin(CGFloat(t * 1.5 + Double(i) * 0.8))
            ctx.drawLayer { layer in
                layer.addFilter(.blur(radius: 4))
                layer.fill(Circle().path(in: CGRect(x: lx - 5, y: ly - 5, width: 10, height: 10)),
                           with: .color(Color(hex: 0xFFD54F).opacity(0.28 * pulse)))
            }
            ctx.fill(Circle().path(in: CGRect(x: lx - 2.5, y: ly - 2.5, width: 5, height: 5)),
                     with: .color(Color(hex: 0xFFD54F).opacity(0.78 * pulse)))
        }
    }

    private func drawLighthouse(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat, t: TimeInterval) {
        guard state.hasLighthouse else { return }
        let lx = size.width * 0.76
        let ly = seaLine - size.height * 0.06
        let towerH: CGFloat = 34
        var tower = Path()
        tower.move(to: CGPoint(x: lx - 7, y: ly))
        tower.addLine(to: CGPoint(x: lx - 5, y: ly - towerH))
        tower.addLine(to: CGPoint(x: lx + 5, y: ly - towerH))
        tower.addLine(to: CGPoint(x: lx + 7, y: ly))
        tower.closeSubpath()
        ctx.fill(tower, with: .color(Color(hex: 0xF5F0E8)))
        ctx.stroke(tower, with: .color(Color(hex: 0xD0C8B8)), lineWidth: 0.8)
        for i in 0..<3 {
            let sy = ly - towerH + CGFloat(i + 1) * towerH / 4
            ctx.stroke(Path { p in
                p.move(to: CGPoint(x: lx - 6 + CGFloat(i) * 0.3, y: sy))
                p.addLine(to: CGPoint(x: lx + 6 - CGFloat(i) * 0.3, y: sy))
            }, with: .color(Color(hex: 0xE57373).opacity(0.45)), lineWidth: 2)
        }
        ctx.fill(Path(CGRect(x: lx - 6, y: ly - towerH - 6, width: 12, height: 6)),
                 with: .color(Color(hex: 0x444444)))
        let pulse = 0.5 + 0.5 * sin(CGFloat(t * 2.0))
        ctx.drawLayer { layer in
            layer.addFilter(.blur(radius: 6))
            layer.fill(Circle().path(in: CGRect(x: lx - 4, y: ly - towerH - 4, width: 8, height: 8)),
                       with: .color(Color(hex: 0xFFD54F).opacity(0.55 * pulse)))
        }
        let beamAngle = CGFloat(t * 0.4).truncatingRemainder(dividingBy: .pi * 2)
        ctx.drawLayer { layer in
            layer.translateBy(x: lx, y: ly - towerH - 3)
            layer.rotate(by: .radians(Double(beamAngle)))
            var beam = Path()
            beam.move(to: CGPoint(x: 0, y: -2))
            beam.addLine(to: CGPoint(x: 90, y: -10))
            beam.addLine(to: CGPoint(x: 90, y: 10))
            beam.addLine(to: CGPoint(x: 0, y: 2))
            beam.closeSubpath()
            layer.fill(beam, with: .color(Color(hex: 0xFFD54F).opacity(0.07)))
        }
    }

    private func drawBoat(ctx: GraphicsContext, size: CGSize, seaLine: CGFloat, t: TimeInterval) {
        guard state.hasBoat else { return }
        let bx = size.width * 0.18
        let by = seaLine + size.height * 0.08 + sin(CGFloat(t * 0.7)) * 2.5
        var hull = Path()
        hull.move(to: CGPoint(x: bx - 13, y: by))
        hull.addLine(to: CGPoint(x: bx + 13, y: by))
        hull.addLine(to: CGPoint(x: bx + 9, y: by + 7))
        hull.addLine(to: CGPoint(x: bx - 9, y: by + 7))
        hull.closeSubpath()
        ctx.fill(hull, with: .color(Color(hex: 0x8B5E3C)))
        ctx.stroke(Path { p in
            p.move(to: CGPoint(x: bx, y: by))
            p.addLine(to: CGPoint(x: bx, y: by - 20))
        }, with: .color(Color(hex: 0x6D4C41)), lineWidth: 1.5)
        var sail = Path()
        sail.move(to: CGPoint(x: bx, y: by - 20))
        sail.addLine(to: CGPoint(x: bx + 12, y: by - 3))
        sail.addLine(to: CGPoint(x: bx, y: by - 3))
        sail.closeSubpath()
        ctx.fill(sail, with: .color(Color.white.opacity(0.82)))
    }
}

struct IslandNightPreview: View {
    @EnvironmentObject private var store: IslandStore

    var body: some View {
        ZStack {
            AuroraBackground()
            VStack(alignment: .leading, spacing: 16) {
                Text("夜色小岛")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 20)
                IslandSceneView(state: IslandState.compute(entries: store.state.entries,
                                                           stats: store.stats,
                                                           hourOverride: 22),
                                height: 320)
                    .padding(.horizontal, 20)
                Spacer()
            }
            .padding(.top, 24)
        }
    }
}