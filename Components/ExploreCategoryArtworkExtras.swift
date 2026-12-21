import SwiftUI

// MARK: - Extra glossy 3D-style Explore illustrations (72x68 canvas, same lighting as the originals)

/// Fill a path with a vertical colour ramp, a soft top gloss and a thin light rim.
private func gloss(_ ctx: inout GraphicsContext, _ p: Path, _ top: Color, _ bottom: Color, rim: Double = 0.35) {
    let r = p.boundingRect
    ctx.fill(p, with: .linearGradient(Gradient(colors: [top, bottom]), startPoint: CGPoint(x: r.minX, y: r.minY), endPoint: CGPoint(x: r.maxX * 0.9 + r.minX * 0.1, y: r.maxY)))
    ctx.fill(p, with: .linearGradient(Gradient(colors: [.white.opacity(0.38), .clear]), startPoint: CGPoint(x: r.minX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.midY + r.height * 0.1)))
    ctx.stroke(p, with: .color(.white.opacity(rim)), lineWidth: 0.6)
}

private func rrect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat = 3) -> Path {
    Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r, style: .continuous)
}

private func ellipse(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path {
    Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h))
}

private func poly(_ pts: [(CGFloat, CGFloat)]) -> Path {
    var p = Path()
    guard let f = pts.first else { return p }
    p.move(to: CGPoint(x: f.0, y: f.1))
    for q in pts.dropFirst() { p.addLine(to: CGPoint(x: q.0, y: q.1)) }
    p.closeSubpath()
    return p
}

private func groundShadow(_ ctx: inout GraphicsContext, y: CGFloat = 58, w: CGFloat = 46) {
    ctx.fill(ellipse(36 - w / 2, y, w, 7), with: .color(.black.opacity(0.14)))
}

private let cream = Color(red: 0.99, green: 0.97, blue: 0.93)
private let silver = Color(red: 0.80, green: 0.82, blue: 0.86)
private let red = Color(red: 0.96, green: 0.27, blue: 0.28)
private let deepRed = Color(red: 0.72, green: 0.12, blue: 0.16)
private let blue = Color(red: 0.25, green: 0.52, blue: 0.97)
private let deepBlue = Color(red: 0.13, green: 0.32, blue: 0.80)
private let green = Color(red: 0.30, green: 0.80, blue: 0.40)
private let deepGreen = Color(red: 0.12, green: 0.55, blue: 0.25)
private let yellow = Color(red: 1.0, green: 0.82, blue: 0.28)
private let orange = Color(red: 1.0, green: 0.60, blue: 0.20)
private let dark = Color(red: 0.22, green: 0.23, blue: 0.27)

extension ExploreCategoryArtworkView {
    /// Drawing for every category that has no hand-built SwiftUI illustration above.
    @ViewBuilder
    func extraArtwork(_ art: ExploreCategoryArtwork) -> some View {
        Canvas { ctx, _ in
            var c = ctx
            switch art {
            case .board: Self.drawKnight(&c)
            case .card: Self.drawCards(&c)
            case .casino: Self.drawDice(&c)
            case .family: Self.drawDomes(&c)
            case .musicGame: Self.drawNotes(&c, a: green, b: blue)
            case .racing: Self.drawFlag(&c)
            case .simulation: Self.drawCabin(&c)
            case .sportsGame: Self.drawSoccer(&c)
            case .strategy: Self.drawStrategyPath(&c)
            case .entertainment: Self.drawPopcorn(&c)
            case .shopping: Self.drawBags(&c)
            case .health: Self.drawRunner(&c)
            case .travel: Self.drawAirplane(&c)
            case .musicApp: Self.drawNotes(&c, a: green, b: blue)
            case .navigation: Self.drawNavBadge(&c)
            case .design: Self.drawSwatches(&c)
            case .books: Self.drawBooks(&c)
            case .weather: Self.drawWeather(&c)
            case .sportsApp: Self.drawPitch(&c)
            case .medical: Self.drawFirstAid(&c)
            case .reference: Self.drawQuote(&c)
            case .developerTools: Self.drawTools(&c)
            case .magazines: Self.drawMagazine(&c)
            case .adventure: Self.drawPirateFlag(&c)
            default: break
            }
        }
    }

    // MARK: Games

    static func drawPawn(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 57, w: 34)
        gloss(&c, ellipse(20, 48, 32, 10), cream, silver)
        gloss(&c, poly([(26, 49), (46, 49), (41, 28), (31, 28)]), cream, silver)
        gloss(&c, ellipse(24, 24, 24, 7), cream, silver)
        gloss(&c, ellipse(26, 7, 20, 20), cream, Color(red: 0.84, green: 0.85, blue: 0.9))
    }

    static func drawCards(_ c: inout GraphicsContext) {
        groundShadow(&c)
        var back = c
        back.translateBy(x: 26, y: 34); back.rotate(by: .degrees(-14))
        gloss(&back, rrect(-14, -22, 28, 40, 4), cream, silver)
        back.fill(heart(at: CGPoint(x: 0, y: -2), size: 12), with: .color(red))
        var front = c
        front.translateBy(x: 44, y: 36); front.rotate(by: .degrees(12))
        gloss(&front, rrect(-14, -22, 28, 40, 4), .white, silver)
        var spade = Path()
        spade.move(to: CGPoint(x: 0, y: -12)); spade.addQuadCurve(to: CGPoint(x: 0, y: 6), control: CGPoint(x: 14, y: -4))
        spade.addQuadCurve(to: CGPoint(x: 0, y: -12), control: CGPoint(x: -14, y: -4))
        front.fill(spade, with: .color(dark))
        front.fill(rrect(-1.5, 3, 3, 8, 1), with: .color(dark))
    }

    private static func heart(at p: CGPoint, size s: CGFloat) -> Path {
        var h = Path()
        h.move(to: CGPoint(x: p.x, y: p.y + s * 0.9))
        h.addCurve(to: CGPoint(x: p.x - s, y: p.y - s * 0.1), control1: CGPoint(x: p.x - s * 0.2, y: p.y + s * 0.6), control2: CGPoint(x: p.x - s, y: p.y + s * 0.4))
        h.addArc(center: CGPoint(x: p.x - s * 0.5, y: p.y - s * 0.1), radius: s * 0.5, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        h.addArc(center: CGPoint(x: p.x + s * 0.5, y: p.y - s * 0.1), radius: s * 0.5, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        h.addCurve(to: CGPoint(x: p.x, y: p.y + s * 0.9), control1: CGPoint(x: p.x + s, y: p.y + s * 0.4), control2: CGPoint(x: p.x + s * 0.2, y: p.y + s * 0.6))
        return h
    }

    static func drawDice(_ c: inout GraphicsContext) {
        groundShadow(&c)
        let topFace = poly([(36, 8), (58, 18), (36, 28), (14, 18)])
        let left = poly([(14, 18), (36, 28), (36, 56), (14, 46)])
        let right = poly([(36, 28), (58, 18), (58, 46), (36, 56)])
        gloss(&c, left, red, deepRed); gloss(&c, right, Color(red: 0.84, green: 0.18, blue: 0.22), deepRed); gloss(&c, topFace, Color(red: 1, green: 0.55, blue: 0.5), red)
        for (x, y) in [(36.0, 18.0), (28.0, 14.0), (44.0, 22.0)] { c.fill(ellipse(CGFloat(x) - 2.2, CGFloat(y) - 1.4, 4.4, 2.8), with: .color(.white)) }
        for (x, y) in [(22.0, 28.0), (28.0, 35.0), (22.0, 38.0)] { c.fill(ellipse(CGFloat(x) - 2, CGFloat(y) - 2, 4, 4), with: .color(.white)) }
        for (x, y) in [(44.0, 36.0), (50.0, 30.0)] { c.fill(ellipse(CGFloat(x) - 2, CGFloat(y) - 2, 4, 4), with: .color(.white)) }
    }

    static func drawFamily(_ c: inout GraphicsContext) {
        groundShadow(&c)
        let figs: [(CGFloat, CGFloat, CGFloat, Color, Color)] = [(18, 36, 0.8, green, deepGreen), (54, 36, 0.8, blue, deepBlue), (36, 28, 1.0, yellow, orange)]
        for (x, y, s, a, b) in figs.sorted(by: { $0.2 < $1.2 }) {
            gloss(&c, poly([(x - 9 * s, y + 22 * s), (x + 9 * s, y + 22 * s), (x + 5 * s, y), (x - 5 * s, y)]), a, b)
            gloss(&c, ellipse(x - 7 * s, y - 14 * s, 14 * s, 14 * s), a.opacity(0.95), b)
        }
    }

    static func drawNotes(_ c: inout GraphicsContext, a: Color, b: Color) {
        groundShadow(&c, w: 36)
        gloss(&c, ellipse(10, 40, 18, 14), b, deepBlue); gloss(&c, rrect(25, 12, 4, 38, 2), b, deepBlue)
        gloss(&c, ellipse(38, 34, 18, 14), a, deepGreen); gloss(&c, rrect(53, 8, 4, 38, 2), a, deepGreen)
        gloss(&c, poly([(25, 12), (57, 5), (57, 14), (25, 21)]), Color(red: 0.9, green: 0.9, blue: 1), b)
    }

    static func drawFlag(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 30)
        gloss(&c, rrect(16, 6, 4, 52, 2), silver, dark)
        let flag = poly([(20, 8), (58, 12), (56, 36), (20, 32)])
        gloss(&c, flag, .white, Color(red: 0.86, green: 0.88, blue: 0.92))
        var cl = c; cl.clip(to: flag)
        for r in 0..<4 { for k in 0..<6 where (r + k) % 2 == 0 {
            cl.fill(rrect(20 + CGFloat(k) * 6.4, 8 + CGFloat(r) * 6.4 + CGFloat(k) * 0.6, 6.4, 6.4, 0), with: .color(dark.opacity(0.88)))
        } }
    }

    static func drawHouseTile(_ c: inout GraphicsContext) {
        groundShadow(&c)
        let tile = poly([(36, 30), (66, 44), (36, 58), (6, 44)])
        gloss(&c, tile, Color(red: 0.55, green: 0.9, blue: 1), Color(red: 0.2, green: 0.7, blue: 0.95))
        gloss(&c, poly([(36, 58), (66, 44), (66, 48), (36, 62)]), Color(red: 0.2, green: 0.65, blue: 0.9), deepBlue)
        gloss(&c, poly([(22, 38), (36, 32), (36, 46), (22, 52)].map { ($0.0 - 2, $0.1 - 8) }), Color(red: 0.95, green: 0.8, blue: 0.6), Color(red: 0.7, green: 0.5, blue: 0.3))
        gloss(&c, poly([(34, 24), (50, 30), (50, 44), (34, 38)]), Color(red: 0.8, green: 0.6, blue: 0.4), Color(red: 0.5, green: 0.35, blue: 0.2))
        gloss(&c, poly([(18, 28), (34, 18), (52, 28), (34, 34)]), Color(red: 0.85, green: 0.35, blue: 0.3), deepRed)
    }

    static func drawSoccer(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 38)
        let ball = ellipse(10, 6, 52, 52)
        gloss(&c, ball, .white, Color(red: 0.78, green: 0.8, blue: 0.85))
        var cl = c; cl.clip(to: ball)
        for (x, y) in [(36.0, 30.0), (36.0, 8.0), (14.0, 26.0), (58.0, 26.0), (22.0, 54.0), (50.0, 54.0)] {
            let r: CGFloat = 8
            cl.fill(poly((0..<5).map { i in let a = Double(i) * 2 * .pi / 5 - .pi / 2; return (CGFloat(x) + r * CGFloat(cos(a)), CGFloat(y) + r * CGFloat(sin(a))) }), with: .color(dark))
        }
    }

    static func drawPopcorn(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 38)
        for (x, y, r) in [(22.0, 12.0, 9.0), (34.0, 7.0, 10.0), (47.0, 12.0, 9.0), (28.0, 18.0, 8.0), (41.0, 18.0, 8.0)] {
            gloss(&c, ellipse(CGFloat(x - r), CGFloat(y - r) , CGFloat(r * 2), CGFloat(r * 2)), .white, Color(red: 1, green: 0.88, blue: 0.5))
        }
        let bucket = poly([(16, 22), (56, 22), (50, 58), (22, 58)])
        gloss(&c, bucket, .white, Color(red: 0.88, green: 0.88, blue: 0.92))
        var cl = c; cl.clip(to: bucket)
        for i in 0..<4 { cl.fill(poly([(16 + CGFloat(i) * 11, 22), (22 + CGFloat(i) * 11, 22), (24 + CGFloat(i) * 9, 58), (18 + CGFloat(i) * 9, 58)]), with: .color(red)) }
        cl.fill(rrect(0, 22, 72, 6, 0), with: .color(.black.opacity(0.08)))
    }

    static func drawBag(_ c: inout GraphicsContext) {
        groundShadow(&c)
        var handle = Path(); handle.addArc(center: CGPoint(x: 36, y: 22), radius: 11, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        c.stroke(handle, with: .color(Color(red: 0.1, green: 0.5, blue: 0.5)), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        gloss(&c, poly([(14, 22), (58, 22), (62, 58), (10, 58)]), Color(red: 0.4, green: 0.9, blue: 0.8), Color(red: 0.1, green: 0.62, blue: 0.62))
        c.fill(ellipse(26, 26, 5, 5), with: .color(.white.opacity(0.9))); c.fill(ellipse(41, 26, 5, 5), with: .color(.white.opacity(0.9)))
        c.fill(rrect(10, 52, 52, 3, 0), with: .color(.black.opacity(0.08)))
    }

    static func drawHeart(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 36)
        gloss(&c, heart(at: CGPoint(x: 36, y: 22), size: 26).applying(.init(translationX: 0, y: 4)), Color(red: 1, green: 0.5, blue: 0.55), deepRed)
        var pulse = Path(); pulse.move(to: CGPoint(x: 14, y: 30)); pulse.addLine(to: CGPoint(x: 26, y: 30)); pulse.addLine(to: CGPoint(x: 31, y: 20)); pulse.addLine(to: CGPoint(x: 38, y: 40)); pulse.addLine(to: CGPoint(x: 43, y: 30)); pulse.addLine(to: CGPoint(x: 58, y: 30))
        c.stroke(pulse, with: .color(.white), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
    }

    static func drawSuitcase(_ c: inout GraphicsContext) {
        groundShadow(&c)
        c.stroke(rrect(26, 6, 20, 14, 4), with: .color(Color(red: 0.55, green: 0.3, blue: 0.1)), lineWidth: 3)
        gloss(&c, rrect(8, 16, 56, 40, 7), Color(red: 1, green: 0.75, blue: 0.35), Color(red: 0.9, green: 0.45, blue: 0.12))
        c.fill(rrect(22, 16, 4, 40, 0), with: .color(Color(red: 0.55, green: 0.3, blue: 0.1).opacity(0.55))); c.fill(rrect(46, 16, 4, 40, 0), with: .color(Color(red: 0.55, green: 0.3, blue: 0.1).opacity(0.55)))
        gloss(&c, rrect(32, 34, 8, 6, 2), yellow, orange)
    }

    static func drawVinyl(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 40)
        gloss(&c, ellipse(8, 6, 54, 52), Color(red: 0.35, green: 0.35, blue: 0.4), Color(red: 0.08, green: 0.08, blue: 0.1))
        for r in [20.0, 14.0] { c.stroke(ellipse(CGFloat(35 - r), CGFloat(32 - r), CGFloat(r * 2), CGFloat(r * 2)), with: .color(.white.opacity(0.12)), lineWidth: 0.8) }
        gloss(&c, ellipse(26, 23, 18, 18), Color(red: 1, green: 0.5, blue: 0.7), Color(red: 0.9, green: 0.2, blue: 0.45))
        c.fill(ellipse(33, 30, 4, 4), with: .color(.white))
        gloss(&c, rrect(52, 4, 4, 30, 2), silver, dark)
    }

    static func drawPin(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 58, w: 26)
        var pin = Path()
        pin.addArc(center: CGPoint(x: 36, y: 24), radius: 20, startAngle: .degrees(160), endAngle: .degrees(20), clockwise: false)
        pin.addQuadCurve(to: CGPoint(x: 36, y: 60), control: CGPoint(x: 50, y: 46)); pin.addQuadCurve(to: CGPoint(x: 17, y: 31), control: CGPoint(x: 22, y: 46)); pin.closeSubpath()
        gloss(&c, pin, Color(red: 1, green: 0.5, blue: 0.45), deepRed)
        c.fill(ellipse(28, 16, 16, 16), with: .color(.white)); c.fill(ellipse(31, 19, 10, 10), with: .color(Color(red: 0.8, green: 0.8, blue: 0.85)))
    }

    static func drawSwatches(_ c: inout GraphicsContext) {
        groundShadow(&c)
        let cols: [(Color, Color)] = [(red, deepRed), (orange, Color(red: 0.8, green: 0.4, blue: 0.1)), (yellow, orange), (green, deepGreen), (blue, deepBlue)]
        for (i, col) in cols.enumerated() {
            var s = c
            s.translateBy(x: 18, y: 56); s.rotate(by: .degrees(-50 + Double(i) * 25))
            gloss(&s, rrect(-5, -50, 10, 50, 3), col.0, col.1)
            s.fill(ellipse(-1.5, -46, 3, 3), with: .color(.white.opacity(0.7)))
        }
    }

    static func drawWeather(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 60, w: 34)
        gloss(&c, ellipse(32, 4, 32, 32), Color(red: 1, green: 0.9, blue: 0.4), orange)
        var cloud = Path()
        cloud.addEllipse(in: CGRect(x: 6, y: 34, width: 26, height: 22)); cloud.addEllipse(in: CGRect(x: 20, y: 26, width: 28, height: 28)); cloud.addEllipse(in: CGRect(x: 38, y: 36, width: 26, height: 20)); cloud.addRect(CGRect(x: 18, y: 44, width: 34, height: 12))
        gloss(&c, cloud, .white, Color(red: 0.78, green: 0.85, blue: 0.95))
    }

    static func drawBasketball(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 38)
        let ball = ellipse(10, 6, 52, 52)
        gloss(&c, ball, Color(red: 1, green: 0.7, blue: 0.35), Color(red: 0.85, green: 0.38, blue: 0.1))
        var cl = c; cl.clip(to: ball)
        let l = dark.opacity(0.75)
        cl.stroke(Path { $0.move(to: CGPoint(x: 36, y: 6)); $0.addLine(to: CGPoint(x: 36, y: 58)) }, with: .color(l), lineWidth: 1.6)
        cl.stroke(Path { $0.move(to: CGPoint(x: 10, y: 32)); $0.addLine(to: CGPoint(x: 62, y: 32)) }, with: .color(l), lineWidth: 1.6)
        cl.stroke(Path { $0.addArc(center: CGPoint(x: -4, y: 32), radius: 30, startAngle: .degrees(-60), endAngle: .degrees(60), clockwise: false) }, with: .color(l), lineWidth: 1.6)
        cl.stroke(Path { $0.addArc(center: CGPoint(x: 76, y: 32), radius: 30, startAngle: .degrees(120), endAngle: .degrees(240), clockwise: false) }, with: .color(l), lineWidth: 1.6)
    }

    static func drawFirstAid(_ c: inout GraphicsContext) {
        groundShadow(&c)
        c.stroke(rrect(26, 8, 20, 12, 4), with: .color(dark.opacity(0.7)), lineWidth: 3)
        gloss(&c, rrect(8, 16, 56, 40, 8), .white, Color(red: 0.84, green: 0.86, blue: 0.9))
        c.fill(rrect(30, 24, 12, 24, 2), with: .color(red)); c.fill(rrect(24, 30, 24, 12, 2), with: .color(red))
        c.fill(rrect(30, 24, 12, 4, 2), with: .color(.white.opacity(0.35)))
    }

    static func drawMagnifier(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 36)
        var h = c; h.translateBy(x: 44, y: 46); h.rotate(by: .degrees(-45))
        gloss(&h, rrect(-4, 0, 8, 24, 3), Color(red: 0.7, green: 0.45, blue: 0.25), Color(red: 0.4, green: 0.22, blue: 0.1))
        c.stroke(ellipse(8, 6, 40, 40), with: .linearGradient(Gradient(colors: [yellow, orange]), startPoint: .zero, endPoint: CGPoint(x: 72, y: 68)), lineWidth: 6)
        c.fill(ellipse(11, 9, 34, 34), with: .linearGradient(Gradient(colors: [Color(red: 0.8, green: 0.95, blue: 1).opacity(0.7), Color(red: 0.4, green: 0.7, blue: 0.95).opacity(0.5)]), startPoint: .zero, endPoint: CGPoint(x: 50, y: 50)))
        c.fill(ellipse(16, 13, 12, 7), with: .color(.white.opacity(0.7)))
    }

    static func drawCodeWindow(_ c: inout GraphicsContext) {
        groundShadow(&c)
        gloss(&c, rrect(6, 10, 60, 44, 7), Color(red: 0.35, green: 0.38, blue: 0.48), Color(red: 0.14, green: 0.15, blue: 0.2))
        for (i, col) in [red, yellow, green].enumerated() { c.fill(ellipse(12 + CGFloat(i) * 7, 15, 4.5, 4.5), with: .color(col)) }
        var code = Path(); code.move(to: CGPoint(x: 26, y: 30)); code.addLine(to: CGPoint(x: 18, y: 38)); code.addLine(to: CGPoint(x: 26, y: 46))
        code.move(to: CGPoint(x: 46, y: 30)); code.addLine(to: CGPoint(x: 54, y: 38)); code.addLine(to: CGPoint(x: 46, y: 46))
        c.stroke(code, with: .color(Color(red: 0.5, green: 0.9, blue: 1)), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        c.stroke(Path { $0.move(to: CGPoint(x: 40, y: 28)); $0.addLine(to: CGPoint(x: 32, y: 48)) }, with: .color(.white.opacity(0.9)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
    }

    // MARK: Matched to the original Explore page

    static func drawKnight(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 58, w: 36)
        gloss(&c, rrect(18, 52, 36, 7, 3), cream, silver)
        gloss(&c, rrect(22, 46, 28, 8, 3), cream, silver)
        let head = poly([(23, 48), (26, 34), (32, 26), (27, 22), (30, 15), (38, 7), (41, 3), (44, 9), (48, 9), (57, 23), (56, 30), (48, 28), (44, 33), (49, 40), (50, 48)])
        gloss(&c, head, cream, Color(red: 0.74, green: 0.76, blue: 0.82))
        c.stroke(Path { $0.move(to: CGPoint(x: 44, y: 11)); $0.addQuadCurve(to: CGPoint(x: 49, y: 38), control: CGPoint(x: 55, y: 22)) }, with: .color(Color(red: 0.55, green: 0.57, blue: 0.64)), lineWidth: 2)
        c.fill(ellipse(36, 14, 3, 3), with: .color(dark)); c.fill(ellipse(34, 8, 4, 2.5), with: .color(.white.opacity(0.7)))
    }

    static func drawDomes(_ c: inout GraphicsContext) {
        groundShadow(&c)
        let figs: [(CGFloat, CGFloat, CGFloat, Color, Color)] = [(20, 22, 0.8, Color(red: 0.4, green: 0.7, blue: 1), deepBlue), (52, 22, 0.8, Color(red: 0.4, green: 0.7, blue: 1), deepBlue), (36, 28, 1.1, Color(red: 0.5, green: 0.95, blue: 0.5), deepGreen)]
        for (x, y, s, a, b) in figs {
            var dome = Path(); dome.addArc(center: CGPoint(x: x, y: y + 24 * s), radius: 13 * s, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false); dome.closeSubpath()
            c.fill(ellipse(x - 14 * s, y + 20 * s, 28 * s, 9 * s), with: .color(b.opacity(0.85)))
            gloss(&c, dome, a.opacity(0.95), b)
            gloss(&c, ellipse(x - 6 * s, y - 2 * s, 12 * s, 12 * s), a, b)
            c.fill(ellipse(x - 3.5 * s, y + 0.5 * s, 4 * s, 3 * s), with: .color(.white.opacity(0.7)))
        }
    }

    static func drawCabin(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 60, w: 34)
        let cy = Color(red: 0.35, green: 0.85, blue: 1)
        for (x, y) in [(36.0, 48.0), (52.0, 40.0), (20.0, 40.0), (36.0, 32.0)] {
            let d = poly([(CGFloat(x), CGFloat(y) - 8), (CGFloat(x) + 17, CGFloat(y)), (CGFloat(x), CGFloat(y) + 8), (CGFloat(x) - 17, CGFloat(y))])
            c.fill(d, with: .color(cy.opacity(0.28))); c.stroke(d, with: .color(cy), lineWidth: 1.6)
        }
        let brown = Color(red: 0.55, green: 0.38, blue: 0.24)
        gloss(&c, poly([(24, 24), (36, 30), (36, 42), (24, 36)]), Color(red: 0.7, green: 0.5, blue: 0.32), brown)
        gloss(&c, poly([(36, 30), (50, 24), (50, 36), (36, 42)]), brown, Color(red: 0.36, green: 0.24, blue: 0.14))
        gloss(&c, poly([(20, 24), (36, 12), (54, 24), (50, 27), (36, 20), (24, 27)]), Color(red: 0.45, green: 0.3, blue: 0.2), Color(red: 0.25, green: 0.16, blue: 0.1))
    }

    static func drawStrategyPath(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 30)
        var path = Path()
        path.move(to: CGPoint(x: 16, y: 54)); path.addCurve(to: CGPoint(x: 44, y: 40), control1: CGPoint(x: 6, y: 30), control2: CGPoint(x: 40, y: 58))
        path.addCurve(to: CGPoint(x: 44, y: 14), control1: CGPoint(x: 52, y: 30), control2: CGPoint(x: 28, y: 24))
        c.stroke(path, with: .color(.black.opacity(0.2)), style: StrokeStyle(lineWidth: 8, lineCap: .round))
        c.stroke(path, with: .linearGradient(Gradient(colors: [Color(red: 0.45, green: 0.3, blue: 0.22), Color(red: 0.2, green: 0.12, blue: 0.1)]), startPoint: .zero, endPoint: CGPoint(x: 72, y: 68)), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        gloss(&c, poly([(44, 4), (54, 18), (34, 18)]), Color(red: 0.4, green: 0.28, blue: 0.2), Color(red: 0.15, green: 0.1, blue: 0.08))
        gloss(&c, ellipse(8, 22, 9, 9), Color(red: 1, green: 0.5, blue: 0.5), deepRed)
        var x = Path(); x.move(to: CGPoint(x: 52, y: 48)); x.addLine(to: CGPoint(x: 62, y: 58)); x.move(to: CGPoint(x: 62, y: 48)); x.addLine(to: CGPoint(x: 52, y: 58))
        c.stroke(x, with: .color(red), style: StrokeStyle(lineWidth: 4, lineCap: .round))
    }

    static func drawPirateFlag(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 30)
        gloss(&c, rrect(12, 4, 4, 56, 2), Color(red: 0.7, green: 0.45, blue: 0.25), Color(red: 0.35, green: 0.2, blue: 0.1))
        var flag = Path(); flag.move(to: CGPoint(x: 16, y: 8)); flag.addCurve(to: CGPoint(x: 66, y: 10), control1: CGPoint(x: 30, y: 0), control2: CGPoint(x: 50, y: 18))
        flag.addLine(to: CGPoint(x: 62, y: 38)); flag.addCurve(to: CGPoint(x: 16, y: 36), control1: CGPoint(x: 48, y: 46), control2: CGPoint(x: 30, y: 30)); flag.closeSubpath()
        gloss(&c, flag, Color(red: 0.3, green: 0.3, blue: 0.34), Color(red: 0.06, green: 0.06, blue: 0.08), rim: 0.2)
        for (a, b) in [((28.0, 16.0), (52.0, 32.0)), ((52.0, 16.0), (28.0, 32.0))] { c.stroke(Path { $0.move(to: CGPoint(x: a.0, y: a.1)); $0.addLine(to: CGPoint(x: b.0, y: b.1)) }, with: .color(.white), style: StrokeStyle(lineWidth: 3, lineCap: .round)) }
        c.fill(ellipse(32, 14, 16, 14), with: .color(.white)); c.fill(rrect(36, 25, 8, 5, 1), with: .color(.white))
        c.fill(ellipse(35, 19, 3.5, 4), with: .color(.black)); c.fill(ellipse(41.5, 19, 3.5, 4), with: .color(.black))
    }

    static func drawAirplane(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 60, w: 30)
        var p = c; p.translateBy(x: 36, y: 32); p.rotate(by: .degrees(-18))
        gloss(&p, poly([(-6, -3), (-20, -22), (-12, -22), (8, -3)]), .white, silver)
        gloss(&p, poly([(-6, 3), (-20, 22), (-12, 22), (8, 3)]), .white, Color(red: 0.7, green: 0.74, blue: 0.82))
        gloss(&p, poly([(-30, -2), (-34, -12), (-28, -12), (-22, -2)]), Color(red: 0.4, green: 0.65, blue: 1), deepBlue)
        gloss(&p, rrect(-32, -4.5, 66, 9, 4.5), .white, Color(red: 0.82, green: 0.86, blue: 0.92))
        p.fill(poly([(34, 0), (24, -4.5), (28, -4.5), (34, -1)]), with: .color(Color(red: 0.3, green: 0.55, blue: 0.95)))
        for i in 0..<6 { p.fill(ellipse(-22 + CGFloat(i) * 6, -2.5, 2.2, 2.2), with: .color(Color(red: 0.3, green: 0.55, blue: 0.95))) }
    }

    static func drawNavBadge(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 58, w: 36)
        gloss(&c, ellipse(10, 6, 52, 52), Color(red: 0.5, green: 0.75, blue: 1), Color(red: 0.1, green: 0.3, blue: 0.85))
        c.stroke(ellipse(12, 8, 48, 48), with: .color(.white.opacity(0.85)), lineWidth: 3)
        c.fill(ellipse(15, 11, 42, 42), with: .linearGradient(Gradient(colors: [Color(red: 0.2, green: 0.5, blue: 1), Color(red: 0.08, green: 0.22, blue: 0.7)]), startPoint: .zero, endPoint: CGPoint(x: 60, y: 60)))
        gloss(&c, poly([(36, 14), (49, 47), (36, 40), (23, 47)]), .white, Color(red: 0.8, green: 0.88, blue: 1))
    }

    static func drawBags(_ c: inout GraphicsContext) {
        groundShadow(&c)
        let handleB = Color(red: 0.5, green: 0.7, blue: 0.9)
        c.stroke(Path { $0.addArc(center: CGPoint(x: 48, y: 16), radius: 8, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false) }, with: .color(handleB), lineWidth: 2.5)
        gloss(&c, poly([(34, 16), (62, 16), (64, 58), (32, 58)]), Color(red: 0.85, green: 0.95, blue: 1), Color(red: 0.45, green: 0.7, blue: 0.95))
        c.stroke(Path { $0.addArc(center: CGPoint(x: 28, y: 26), radius: 9, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false) }, with: .color(deepGreen), lineWidth: 3)
        gloss(&c, poly([(10, 26), (46, 26), (49, 62), (7, 62)]), Color(red: 0.5, green: 0.92, blue: 0.5), Color(red: 0.15, green: 0.62, blue: 0.25))
        c.stroke(Path { $0.move(to: CGPoint(x: 20, y: 38)); $0.addLine(to: CGPoint(x: 20, y: 48)); $0.addArc(center: CGPoint(x: 28, y: 48), radius: 8, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true); $0.addLine(to: CGPoint(x: 36, y: 38)) }, with: .color(.white.opacity(0.9)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
    }

    static func drawRunner(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 62, w: 30)
        let skin = Color(red: 0.96, green: 0.76, blue: 0.62)
        func limb(_ pts: [(CGFloat, CGFloat)], _ w: CGFloat, _ col: Color) {
            var p = Path(); p.move(to: CGPoint(x: pts[0].0, y: pts[0].1)); for q in pts.dropFirst() { p.addLine(to: CGPoint(x: q.0, y: q.1)) }
            c.stroke(p, with: .color(col), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round))
        }
        limb([(34, 40), (24, 50), (14, 58)], 6, skin)
        limb([(36, 40), (48, 46), (44, 58)], 6.5, skin)
        limb([(38, 22), (48, 30), (56, 22)], 5, skin)
        limb([(36, 22), (26, 26), (24, 36)], 5, skin)
        limb([(37, 20), (35, 38)], 11, Color(red: 0.55, green: 0.85, blue: 0.6))
        limb([(35, 38), (37, 44)], 12, Color(red: 0.4, green: 0.7, blue: 0.5))
        c.fill(ellipse(32, 4, 11, 12), with: .color(skin)); c.fill(ellipse(31, 2, 14, 7), with: .color(Color(red: 0.3, green: 0.2, blue: 0.15)))
        for (x, y) in [(10.0, 57.0), (42.0, 58.0)] { c.fill(ellipse(CGFloat(x), CGFloat(y), 9, 5), with: .color(.white)) }
    }

    static func drawQuote(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 58, w: 40)
        var t = c; t.translateBy(x: 38, y: 32); t.rotate(by: .degrees(8))
        gloss(&t, rrect(-26, -24, 52, 46, 9), cream, Color(red: 0.82, green: 0.82, blue: 0.84))
        t.fill(rrect(-22, 20, 44, 2.5, 1), with: .color(.black.opacity(0.1)))
        for dx in [-12.0, 6.0] {
            let x = CGFloat(dx)
            t.fill(ellipse(x, -12, 13, 13), with: .color(dark))
            t.fill(Path { $0.move(to: CGPoint(x: x + 13, y: -5)); $0.addCurve(to: CGPoint(x: x + 5, y: 12), control1: CGPoint(x: x + 13, y: 6), control2: CGPoint(x: x + 9, y: 10)); $0.addLine(to: CGPoint(x: x + 2, y: 8)); $0.addCurve(to: CGPoint(x: x + 7, y: 0), control1: CGPoint(x: x + 5, y: 6), control2: CGPoint(x: x + 7, y: 4)); $0.closeSubpath() }, with: .color(dark))
        }
    }

    static func drawPitch(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 60, w: 54)
        gloss(&c, poly([(4, 36), (4, 42), (34, 58), (34, 52)]), Color(red: 0.6, green: 0.4, blue: 0.2), Color(red: 0.4, green: 0.25, blue: 0.12))
        gloss(&c, poly([(34, 52), (34, 58), (68, 42), (68, 36)]), Color(red: 0.5, green: 0.33, blue: 0.16), Color(red: 0.3, green: 0.18, blue: 0.08))
        let top = poly([(4, 36), (38, 18), (68, 36), (34, 52)])
        gloss(&c, top, Color(red: 0.45, green: 0.78, blue: 0.3), Color(red: 0.12, green: 0.52, blue: 0.2))
        c.stroke(top, with: .color(.white.opacity(0.85)), lineWidth: 1.2)
        c.stroke(Path { $0.move(to: CGPoint(x: 21, y: 27)); $0.addLine(to: CGPoint(x: 51, y: 44)) }, with: .color(.white.opacity(0.85)), lineWidth: 1.2)
        c.stroke(ellipse(29, 29, 14, 8), with: .color(.white.opacity(0.85)), lineWidth: 1.2)
        for (x, y, col) in [(20.0, 38.0, blue), (28.0, 34.0, blue), (44.0, 30.0, red), (50.0, 36.0, red), (37.0, 36.0, .white)] { c.fill(ellipse(CGFloat(x) - 2, CGFloat(y) - 2, 4, 4), with: .color(col)) }
    }

    static func drawTools(_ c: inout GraphicsContext) {
        groundShadow(&c, w: 34)
        var w = c; w.translateBy(x: 36, y: 34); w.rotate(by: .degrees(-45))
        gloss(&w, rrect(-3.5, -24, 7, 50, 3), Color(red: 0.85, green: 0.87, blue: 0.9), Color(red: 0.5, green: 0.52, blue: 0.58))
        w.stroke(ellipse(-9, -34, 18, 18), with: .linearGradient(Gradient(colors: [silver, Color(red: 0.45, green: 0.47, blue: 0.54)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: 20)), lineWidth: 6)
        w.fill(rrect(-3, -36, 6, 10, 1), with: .color(.black.opacity(0.6)))
        var s = c; s.translateBy(x: 36, y: 34); s.rotate(by: .degrees(45))
        gloss(&s, rrect(-1.8, -24, 3.6, 40, 1), Color(red: 0.85, green: 0.87, blue: 0.9), Color(red: 0.5, green: 0.52, blue: 0.58))
        gloss(&s, rrect(-5, 14, 10, 20, 4), Color(red: 0.4, green: 0.65, blue: 1), deepBlue)
        gloss(&s, poly([(-3, -26), (3, -26), (2, -22), (-2, -22)]), silver, dark)
    }

    static func drawBooks(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 60, w: 52)
        let books: [(CGFloat, CGFloat, CGFloat, Color, Color)] = [(8, 20, 12, Color(red: 1, green: 0.55, blue: 0.2), Color(red: 0.8, green: 0.3, blue: 0.1)), (20, 12, 12, Color(red: 0.95, green: 0.3, blue: 0.25), deepRed), (32, 18, 11, Color(red: 1, green: 0.5, blue: 0.15), Color(red: 0.8, green: 0.3, blue: 0.08)), (43, 22, 12, Color(red: 0.9, green: 0.2, blue: 0.2), deepRed)]
        for (x, top, w, a, b) in books {
            gloss(&c, rrect(x, top, w, 58 - top, 2), a, b)
            c.fill(rrect(x + 2, top + 6, w - 4, 6, 1), with: .color(yellow.opacity(0.9)))
            c.fill(rrect(x + 2, top + 16, w - 4, 2, 1), with: .color(yellow.opacity(0.7)))
        }
        var lean = c; lean.translateBy(x: 60, y: 58); lean.rotate(by: .degrees(14))
        gloss(&lean, rrect(-6, -42, 12, 42, 2), Color(red: 1, green: 0.78, blue: 0.3), Color(red: 0.9, green: 0.5, blue: 0.1))
    }

    static func drawMagazine(_ c: inout GraphicsContext) {
        groundShadow(&c, y: 60, w: 36)
        for i in 0..<3 {
            var s = c; s.translateBy(x: 36, y: 34); s.rotate(by: .degrees(8 - Double(i) * 3))
            gloss(&s, rrect(-17 + CGFloat(i), -26, 34, 48, 2), .white, Color(red: 0.85, green: 0.88, blue: 0.94))
        }
        var m = c; m.translateBy(x: 36, y: 34); m.rotate(by: .degrees(8))
        gloss(&m, rrect(-17, -26, 34, 48, 2), Color(red: 0.95, green: 0.97, blue: 1), Color(red: 0.8, green: 0.86, blue: 0.95))
        m.fill(rrect(-14, -23, 28, 34, 1), with: .linearGradient(Gradient(colors: [Color(red: 0.4, green: 0.7, blue: 1), Color(red: 0.2, green: 0.4, blue: 0.9)]), startPoint: CGPoint(x: 0, y: -23), endPoint: CGPoint(x: 0, y: 11)))
        m.fill(ellipse(2, -16, 8, 8), with: .color(yellow))
        m.fill(poly([(-14, 11), (-4, -4), (4, 4), (10, -2), (14, 11)]), with: .color(Color(red: 0.2, green: 0.6, blue: 0.4)))
    }
}
