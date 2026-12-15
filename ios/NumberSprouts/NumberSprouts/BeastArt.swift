//  BeastArt.swift — draws every beast from parts, in one house style.
//
//  A beast is a body (round, tall, blob, bird, long, ghost) with ears, a tail,
//  something on its back and something on its head, in three colours, with a
//  thick ink outline and big shiny eyes. Everything is drawn in a 100 × 100
//  box and scaled, so a beast looks the same on a map dot or in a battle.
//  Pure SwiftUI (no UIKit), so tools/beast-sheet.swift can render a sheet of
//  all of them on the Mac.

import SwiftUI

struct BeastLook {
    enum Body { case round, tall, blob, bird, long, ghost }
    enum Ears { case none, pointy, round, bunny, fins, leaves, horns, antennae, tufts }
    enum Tail { case none, flame, leaf, bolt, fin, puff, curl, spike }
    enum Back { case none, shell, spikes, wings, bigWings, crystals }
    enum Top { case none, flame, sprout, gem, crown, tuft, star }
    enum Eyes { case big, fierce, sleepy, tiny }

    var body: Body = .round
    var ears: Ears = .none
    var tail: Tail = .none
    var back: Back = .none
    var top: Top = .none
    var eyes: Eyes = .big
    var skin: UInt32
    var belly: UInt32
    var accent: UInt32
    /// 0.75 for a baby, 1 for a grown beast; it stands on the same ground.
    var size: CGFloat = 1
    var snout = false
    var cheeks = true
}

extension Color {
    init(rgb: UInt32) {
        self.init(red: Double((rgb >> 16) & 0xFF) / 255, green: Double((rgb >> 8) & 0xFF) / 255, blue: Double(rgb & 0xFF) / 255)
    }
}

/// One beast, drawn. `silhouette` hides it in shadow for the Beast Book.
struct BeastArt: View {
    let look: BeastLook
    var silhouette = false

    var body: some View {
        Canvas { ctx, size in
            let s = min(size.width, size.height) / 100
            ctx.translateBy(x: (size.width - 100 * s) / 2, y: (size.height - 100 * s) / 2)
            ctx.scaleBy(x: s, y: s)
            BeastPainter(look: look, silhouette: silhouette).paint(&ctx)
        }
        .opacity(silhouette ? 0.28 : 1)
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

private struct BeastPainter {
    let look: BeastLook
    let silhouette: Bool

    static let ink = Color(rgb: 0x2A2335)
    static let line: CGFloat = 2.4

    /// Shadow for beasts not found yet: grey that shows on light and dark.
    static let shade = Color.primary          // drawn solid, then the whole beast is faded
    var skin: Color { silhouette ? Self.shade : Color(rgb: look.skin) }
    var belly: Color { silhouette ? Self.shade : Color(rgb: look.belly) }
    var accent: Color { silhouette ? Self.shade : Color(rgb: look.accent) }
    var glow: Color { silhouette ? Self.shade : Color(rgb: 0xFFE27A) }

    // MARK: Body plan

    struct Plan {
        var head: CGPoint
        var r: CGFloat
        var torso: CGRect?
        var feet: [CGRect]
        var arms: [CGRect]
        var face: CGPoint            // where the eyes sit
    }

    var plan: Plan {
        switch look.body {
        case .round:
            return Plan(head: CGPoint(x: 50, y: 43), r: 21, torso: CGRect(x: 29, y: 52, width: 42, height: 36),
                        feet: [CGRect(x: 31, y: 82, width: 15, height: 10), CGRect(x: 54, y: 82, width: 15, height: 10)],
                        arms: [CGRect(x: 25, y: 61, width: 10, height: 14), CGRect(x: 65, y: 61, width: 10, height: 14)],
                        face: CGPoint(x: 50, y: 45))
        case .tall:
            return Plan(head: CGPoint(x: 50, y: 34), r: 19, torso: CGRect(x: 33, y: 45, width: 34, height: 42),
                        feet: [CGRect(x: 33, y: 83, width: 14, height: 9), CGRect(x: 53, y: 83, width: 14, height: 9)],
                        arms: [CGRect(x: 27, y: 54, width: 9, height: 16), CGRect(x: 64, y: 54, width: 9, height: 16)],
                        face: CGPoint(x: 50, y: 36))
        case .long:
            return Plan(head: CGPoint(x: 50, y: 35), r: 19, torso: CGRect(x: 32, y: 48, width: 36, height: 39),
                        feet: [CGRect(x: 32, y: 83, width: 15, height: 9), CGRect(x: 53, y: 83, width: 15, height: 9)],
                        arms: [CGRect(x: 27, y: 58, width: 9, height: 14), CGRect(x: 64, y: 58, width: 9, height: 14)],
                        face: CGPoint(x: 50, y: 33))
        case .bird:
            return Plan(head: CGPoint(x: 50, y: 40), r: 20, torso: CGRect(x: 30, y: 47, width: 40, height: 41),
                        feet: [CGRect(x: 37, y: 85, width: 10, height: 7), CGRect(x: 53, y: 85, width: 10, height: 7)],
                        arms: [], face: CGPoint(x: 50, y: 40))
        case .blob:
            return Plan(head: CGPoint(x: 50, y: 60), r: 29, torso: nil,
                        feet: [CGRect(x: 32, y: 83, width: 14, height: 9), CGRect(x: 54, y: 83, width: 14, height: 9)],
                        arms: [], face: CGPoint(x: 50, y: 56))
        case .ghost:
            return Plan(head: CGPoint(x: 50, y: 48), r: 25, torso: nil, feet: [], arms: [], face: CGPoint(x: 50, y: 50))
        }
    }

    // MARK: Paint

    func paint(_ ctx: inout GraphicsContext) {
        let p = plan
        // Shadow on the ground, unscaled so every beast stands on the same spot.
        if !silhouette { ctx.fill(Path(ellipseIn: CGRect(x: 30, y: 89, width: 40, height: 7)), with: .color(.black.opacity(0.14))) }

        ctx.translateBy(x: 50, y: 93)
        ctx.scaleBy(x: look.size, y: look.size)
        ctx.translateBy(x: -50, y: -93)

        drawTail(&ctx, p)
        drawBack(&ctx, p)
        for f in p.feet { blob(&ctx, Path(ellipseIn: f), look.body == .bird ? glow : skin) }
        if let t = p.torso {
            blob(&ctx, Path(ellipseIn: t), skin)
            if !silhouette {
                let b = CGRect(x: t.minX + t.width * 0.2, y: t.minY + t.height * 0.22, width: t.width * 0.6, height: t.height * 0.68)
                ctx.fill(Path(ellipseIn: b), with: .color(belly))
            }
        }
        for a in p.arms { blob(&ctx, Path(ellipseIn: a), skin) }
        if look.back == .wings || look.back == .bigWings, look.body == .bird { drawWings(&ctx, p, front: true) }
        drawEars(&ctx, p)
        drawHead(&ctx, p)
        if look.snout { drawSnout(&ctx, p) }
        if look.body == .bird { drawBeak(&ctx, p) }
        drawTop(&ctx, p)
        if !silhouette { drawFace(&ctx, p) }
    }

    /// Fill with a colour, then the ink outline.
    private func blob(_ ctx: inout GraphicsContext, _ path: Path, _ color: Color) {
        if silhouette { ctx.fill(path, with: .color(Self.shade)); return }
        ctx.fill(path, with: .color(color))
        ctx.stroke(path, with: .color(Self.ink), style: StrokeStyle(lineWidth: Self.line, lineCap: .round, lineJoin: .round))
    }

    /// A thick outlined stroke: a tube, for curly tails and antennae.
    private func tube(_ ctx: inout GraphicsContext, _ path: Path, _ color: Color, width: CGFloat) {
        if silhouette { ctx.stroke(path, with: .color(Self.shade), style: StrokeStyle(lineWidth: width + Self.line * 2, lineCap: .round)); return }
        ctx.stroke(path, with: .color(Self.ink), style: StrokeStyle(lineWidth: width + Self.line * 2, lineCap: .round, lineJoin: .round))
        ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    /// A point on the head's rim, `deg` degrees from straight up (negative is left).
    private func rim(_ p: Plan, _ deg: CGFloat, _ dist: CGFloat = 1) -> CGPoint {
        let a = deg * .pi / 180
        return CGPoint(x: p.head.x + p.r * dist * sin(a), y: p.head.y - p.r * dist * cos(a))
    }

    // MARK: Head

    private func headPath(_ p: Plan) -> Path {
        if look.body == .ghost {
            var path = Path()
            let c = p.head, r = p.r, bottom: CGFloat = 86
            path.move(to: CGPoint(x: c.x - r, y: c.y))
            path.addArc(center: c, radius: r, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            path.addLine(to: CGPoint(x: c.x + r, y: bottom - 6))
            let w = 2 * r / 3
            for i in 0..<3 {
                let x0 = c.x + r - CGFloat(i) * w
                path.addQuadCurve(to: CGPoint(x: x0 - w / 2, y: bottom - 2), control: CGPoint(x: x0 - w * 0.1, y: bottom + 4))
                path.addQuadCurve(to: CGPoint(x: x0 - w, y: bottom - 6), control: CGPoint(x: x0 - w * 0.9, y: bottom + 4))
            }
            path.closeSubpath()
            return path
        }
        return Path(ellipseIn: CGRect(x: p.head.x - p.r, y: p.head.y - p.r, width: p.r * 2, height: p.r * 2))
    }

    private func drawHead(_ ctx: inout GraphicsContext, _ p: Plan) {
        blob(&ctx, headPath(p), skin)
        guard !silhouette else { return }
        if look.body == .blob || look.body == .ghost {
            let b = CGRect(x: p.head.x - p.r * 0.55, y: p.face.y + p.r * 0.32, width: p.r * 1.1, height: p.r * 0.62)
            ctx.fill(Path(ellipseIn: b), with: .color(belly))
        }
        // A soft shine, top left.
        ctx.fill(Path(ellipseIn: CGRect(x: p.head.x - p.r * 0.7, y: p.head.y - p.r * 0.78, width: p.r * 0.55, height: p.r * 0.32)),
                 with: .color(.white.opacity(0.32)))
    }

    private func drawSnout(_ ctx: inout GraphicsContext, _ p: Plan) {
        let r = CGRect(x: p.face.x - p.r * 0.36, y: p.face.y + p.r * 0.26, width: p.r * 0.72, height: p.r * 0.4)
        blob(&ctx, Path(ellipseIn: r), belly)
        guard !silhouette else { return }
        // One small nose at the tip, not two nostrils.
        ctx.fill(Path(ellipseIn: CGRect(x: p.face.x - 2.2, y: r.minY + 1.8, width: 4.4, height: 2.8)), with: .color(Self.ink))
    }

    private func drawBeak(_ ctx: inout GraphicsContext, _ p: Plan) {
        var b = Path()
        let y = p.face.y + p.r * 0.28
        b.move(to: CGPoint(x: p.face.x - 5, y: y))
        b.addLine(to: CGPoint(x: p.face.x + 5, y: y))
        b.addQuadCurve(to: CGPoint(x: p.face.x, y: y + 9), control: CGPoint(x: p.face.x + 4, y: y + 6))
        b.addQuadCurve(to: CGPoint(x: p.face.x - 5, y: y), control: CGPoint(x: p.face.x - 4, y: y + 6))
        blob(&ctx, b, glow)
    }

    // MARK: Face

    private func drawFace(_ ctx: inout GraphicsContext, _ p: Plan) {
        let r = p.r, ey = p.face.y + r * 0.02, dx = r * (look.snout ? 0.42 : 0.38)
        let w = r * 0.27, h = r * 0.36
        for side in [-1, 1] as [CGFloat] {
            let ex = p.face.x + side * dx
            switch look.eyes {
            case .sleepy:
                var arc = Path()
                arc.move(to: CGPoint(x: ex - w * 0.6, y: ey))
                arc.addQuadCurve(to: CGPoint(x: ex + w * 0.6, y: ey), control: CGPoint(x: ex, y: ey + h * 0.55))
                ctx.stroke(arc, with: .color(Self.ink), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
            case .tiny:
                ctx.fill(Path(ellipseIn: CGRect(x: ex - w * 0.3, y: ey - h * 0.3, width: w * 0.6, height: h * 0.6)), with: .color(Self.ink))
            case .big, .fierce:
                ctx.fill(Path(ellipseIn: CGRect(x: ex - w / 2, y: ey - h / 2, width: w, height: h)), with: .color(Self.ink))
                ctx.fill(Path(ellipseIn: CGRect(x: ex - w * 0.32, y: ey - h * 0.36, width: w * 0.42, height: w * 0.42)), with: .color(.white))
                ctx.fill(Path(ellipseIn: CGRect(x: ex + w * 0.08, y: ey + h * 0.12, width: w * 0.2, height: w * 0.2)), with: .color(.white.opacity(0.85)))
                if look.eyes == .fierce {
                    var brow = Path()
                    brow.move(to: CGPoint(x: ex + side * w * 0.9, y: ey - h * 0.95))
                    brow.addLine(to: CGPoint(x: ex - side * w * 0.6, y: ey - h * 0.55))
                    ctx.stroke(brow, with: .color(Self.ink), style: StrokeStyle(lineWidth: 2.8, lineCap: .round))
                }
            }
            if look.cheeks {
                ctx.fill(Path(ellipseIn: CGRect(x: ex + side * r * 0.12 - r * 0.13, y: ey + h * 0.62, width: r * 0.26, height: r * 0.14)),
                         with: .color(Color(rgb: 0xFF7F9A).opacity(0.55)))
            }
        }
        guard look.body != .bird else { return }
        // A little "w" smile, under the snout when there is one.
        let my = look.snout ? p.face.y + r * 0.5 : p.face.y + r * 0.36
        let mw = r * (look.snout ? 0.1 : 0.14)
        var m = Path()
        m.move(to: CGPoint(x: p.face.x - mw * 1.6, y: my - 1))
        m.addQuadCurve(to: CGPoint(x: p.face.x, y: my), control: CGPoint(x: p.face.x - mw * 0.8, y: my + 3.4))
        m.addQuadCurve(to: CGPoint(x: p.face.x + mw * 1.6, y: my - 1), control: CGPoint(x: p.face.x + mw * 0.8, y: my + 3.4))
        ctx.stroke(m, with: .color(Self.ink), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
    }

    // MARK: Ears

    private func drawEars(_ ctx: inout GraphicsContext, _ p: Plan) {
        for side in [-1, 1] as [CGFloat] {
            switch look.ears {
            case .none: break
            case .pointy, .tufts:
                let tall: CGFloat = look.ears == .pointy ? 1.72 : 1.42
                let a = rim(p, side * 62, 0.92), b = rim(p, side * 14, 0.92), tip = rim(p, side * 40, tall)
                var e = Path(); e.move(to: a); e.addQuadCurve(to: tip, control: rim(p, side * 58, 1.4)); e.addLine(to: b); e.closeSubpath()
                blob(&ctx, e, skin)
                if look.ears == .pointy && !silhouette {
                    let ia = rim(p, side * 52, 1.0), ib = rim(p, side * 26, 1.0), it = rim(p, side * 40, tall - 0.28)
                    var i = Path(); i.move(to: ia); i.addLine(to: it); i.addLine(to: ib); i.closeSubpath()
                    ctx.fill(i, with: .color(accent))
                }
            case .round:
                let c = rim(p, side * 46, 0.95), rr = p.r * 0.4
                blob(&ctx, Path(ellipseIn: CGRect(x: c.x - rr, y: c.y - rr, width: rr * 2, height: rr * 2)), skin)
                if !silhouette {
                    let ir = rr * 0.55
                    ctx.fill(Path(ellipseIn: CGRect(x: c.x - ir, y: c.y - ir, width: ir * 2, height: ir * 2)), with: .color(accent))
                }
            case .bunny:
                let c = rim(p, side * 22, 1.45)
                let rect = CGRect(x: -p.r * 0.24, y: -p.r * 0.72, width: p.r * 0.48, height: p.r * 1.44)
                let t = CGAffineTransform(translationX: c.x, y: c.y).rotated(by: side * 0.32)
                blob(&ctx, Path(ellipseIn: rect).applying(t), skin)
                if !silhouette {
                    ctx.fill(Path(ellipseIn: rect.insetBy(dx: p.r * 0.1, dy: p.r * 0.2)).applying(t), with: .color(accent))
                }
            case .fins:
                let a = rim(p, side * 70, 0.9), b = rim(p, side * 112, 0.9), tip = rim(p, side * 82, 1.62)
                var f = Path(); f.move(to: a)
                f.addQuadCurve(to: tip, control: rim(p, side * 66, 1.35))
                f.addQuadCurve(to: b, control: rim(p, side * 100, 1.25))
                f.closeSubpath()
                blob(&ctx, f, accent)
            case .leaves:
                leaf(&ctx, from: rim(p, side * 30, 0.9), to: rim(p, side * 52, 1.75), width: p.r * 0.5, color: accent)
            case .horns:
                let a = rim(p, side * 46, 0.86), b = rim(p, side * 24, 0.86), tip = rim(p, side * 44, 1.6)
                var h = Path(); h.move(to: a)
                h.addQuadCurve(to: tip, control: rim(p, side * 58, 1.3))
                h.addQuadCurve(to: b, control: rim(p, side * 36, 1.2))
                h.closeSubpath()
                blob(&ctx, h, silhouette ? skin : Color(rgb: 0xF6E7C8))
            case .antennae:
                let base = rim(p, side * 18, 0.9), tip = rim(p, side * 30, 1.62)
                var line = Path(); line.move(to: base); line.addQuadCurve(to: tip, control: rim(p, side * 12, 1.4))
                tube(&ctx, line, skin, width: 2.2)
                blob(&ctx, Path(ellipseIn: CGRect(x: tip.x - 4.5, y: tip.y - 4.5, width: 9, height: 9)), accent)
            }
        }
    }

    // MARK: Top of the head

    private func drawTop(_ ctx: inout GraphicsContext, _ p: Plan) {
        let top = CGPoint(x: p.head.x, y: p.head.y - p.r)
        switch look.top {
        case .none: break
        case .flame:
            flame(&ctx, base: CGPoint(x: top.x, y: top.y + 3), height: p.r * 0.95, width: p.r * 0.75, lean: 0.15)
        case .sprout:
            var stem = Path(); stem.move(to: CGPoint(x: top.x, y: top.y + 1)); stem.addQuadCurve(to: CGPoint(x: top.x + 1, y: top.y - 7), control: CGPoint(x: top.x + 2, y: top.y - 3))
            tube(&ctx, stem, Color(rgb: silhouette ? 0x3A3550 : 0x5DBB4E), width: 1.8)
            let green = silhouette ? skin : Color(rgb: 0x7DD35E)
            leaf(&ctx, from: CGPoint(x: top.x + 1, y: top.y - 7), to: CGPoint(x: top.x - 11, y: top.y - 13), width: 7, color: green)
            leaf(&ctx, from: CGPoint(x: top.x + 1, y: top.y - 7), to: CGPoint(x: top.x + 12, y: top.y - 14), width: 7, color: green)
        case .gem:
            let c = CGPoint(x: p.face.x, y: p.face.y - p.r * 0.52), g: CGFloat = 5
            var d = Path(); d.move(to: CGPoint(x: c.x, y: c.y - g)); d.addLine(to: CGPoint(x: c.x + g * 0.8, y: c.y))
            d.addLine(to: CGPoint(x: c.x, y: c.y + g)); d.addLine(to: CGPoint(x: c.x - g * 0.8, y: c.y)); d.closeSubpath()
            blob(&ctx, d, accent)
        case .crown:
            let w = p.r * 0.95, h: CGFloat = 10, y = top.y + 3
            var c = Path(); c.move(to: CGPoint(x: top.x - w / 2, y: y))
            c.addLine(to: CGPoint(x: top.x - w / 2, y: y - h)); c.addLine(to: CGPoint(x: top.x - w / 4, y: y - h * 0.5))
            c.addLine(to: CGPoint(x: top.x, y: y - h * 1.25)); c.addLine(to: CGPoint(x: top.x + w / 4, y: y - h * 0.5))
            c.addLine(to: CGPoint(x: top.x + w / 2, y: y - h)); c.addLine(to: CGPoint(x: top.x + w / 2, y: y)); c.closeSubpath()
            blob(&ctx, c, silhouette ? skin : Color(rgb: 0xFFD15C))
        case .tuft:
            for (dx, lean) in [(-5, -7), (0, 0), (5, 7)] as [(CGFloat, CGFloat)] {
                var t = Path(); t.move(to: CGPoint(x: top.x + dx - 3.5, y: top.y + 3))
                t.addQuadCurve(to: CGPoint(x: top.x + dx + lean, y: top.y - 9), control: CGPoint(x: top.x + dx - 3, y: top.y - 5))
                t.addQuadCurve(to: CGPoint(x: top.x + dx + 3.5, y: top.y + 3), control: CGPoint(x: top.x + dx + 3, y: top.y - 3))
                t.closeSubpath()
                blob(&ctx, t, accent)
            }
        case .star:
            star(&ctx, center: CGPoint(x: p.face.x, y: p.face.y - p.r * 0.55), r: 5.5, color: silhouette ? skin : Color(rgb: 0xFFD15C))
        }
    }

    // MARK: Tail and back

    private func tailAnchor(_ p: Plan) -> CGPoint {
        if let t = p.torso { return CGPoint(x: t.maxX - 5, y: t.midY + 6) }
        return CGPoint(x: p.head.x + p.r * 0.8, y: p.head.y + p.r * 0.45)
    }

    private func drawTail(_ ctx: inout GraphicsContext, _ p: Plan) {
        let a = tailAnchor(p)
        switch look.tail {
        case .none: break
        case .flame:
            var stub = Path(); stub.move(to: a); stub.addQuadCurve(to: CGPoint(x: a.x + 14, y: a.y - 8), control: CGPoint(x: a.x + 12, y: a.y + 4))
            tube(&ctx, stub, skin, width: 7)
            flame(&ctx, base: CGPoint(x: a.x + 15, y: a.y - 6), height: 24, width: 15, lean: 0.35)
        case .leaf:
            var stem = Path(); stem.move(to: a); stem.addQuadCurve(to: CGPoint(x: a.x + 12, y: a.y - 6), control: CGPoint(x: a.x + 10, y: a.y + 4))
            tube(&ctx, stem, skin, width: 6)
            leaf(&ctx, from: CGPoint(x: a.x + 12, y: a.y - 6), to: CGPoint(x: a.x + 28, y: a.y - 30), width: 15, color: accent)
        case .bolt:
            let pts: [CGPoint] = [(0, 2), (12, -6), (9, -10), (22, -20), (17, -9), (21, -7), (6, 6)].map { CGPoint(x: a.x + $0.0, y: a.y + $0.1) }
            var b = Path(); b.addLines(pts); b.closeSubpath()
            blob(&ctx, b, accent)
        case .fin:
            var stem = Path(); stem.move(to: a); stem.addQuadCurve(to: CGPoint(x: a.x + 12, y: a.y - 2), control: CGPoint(x: a.x + 8, y: a.y + 4))
            tube(&ctx, stem, skin, width: 7)
            let e = CGPoint(x: a.x + 12, y: a.y - 2)
            var f = Path(); f.move(to: e)
            f.addQuadCurve(to: CGPoint(x: e.x + 14, y: e.y - 16), control: CGPoint(x: e.x + 2, y: e.y - 14))
            f.addQuadCurve(to: CGPoint(x: e.x + 9, y: e.y + 1), control: CGPoint(x: e.x + 8, y: e.y - 6))
            f.addQuadCurve(to: CGPoint(x: e.x + 16, y: e.y + 12), control: CGPoint(x: e.x + 14, y: e.y + 4))
            f.addQuadCurve(to: e, control: CGPoint(x: e.x + 4, y: e.y + 10))
            blob(&ctx, f, accent)
        case .puff:
            blob(&ctx, Path(ellipseIn: CGRect(x: a.x - 2, y: a.y - 10, width: 17, height: 17)), accent)
        case .curl:
            var c = Path(); c.move(to: a)
            c.addCurve(to: CGPoint(x: a.x + 22, y: a.y - 18), control1: CGPoint(x: a.x + 20, y: a.y + 8), control2: CGPoint(x: a.x + 30, y: a.y - 6))
            c.addQuadCurve(to: CGPoint(x: a.x + 12, y: a.y - 16), control: CGPoint(x: a.x + 16, y: a.y - 26))
            tube(&ctx, c, skin, width: 6.5)
        case .spike:
            var c = Path(); c.move(to: a); c.addQuadCurve(to: CGPoint(x: a.x + 20, y: a.y - 12), control: CGPoint(x: a.x + 18, y: a.y + 6))
            tube(&ctx, c, skin, width: 7)
            let e = CGPoint(x: a.x + 20, y: a.y - 12)
            var d = Path(); d.move(to: CGPoint(x: e.x - 5, y: e.y + 2)); d.addLine(to: CGPoint(x: e.x + 4, y: e.y - 11))
            d.addLine(to: CGPoint(x: e.x + 6, y: e.y + 3)); d.addLine(to: CGPoint(x: e.x, y: e.y + 6)); d.closeSubpath()
            blob(&ctx, d, accent)
        }
    }

    private func drawBack(_ ctx: inout GraphicsContext, _ p: Plan) {
        switch look.back {
        case .none: break
        case .shell:
            let base = p.torso ?? CGRect(x: p.head.x - p.r, y: p.head.y - p.r * 0.2, width: p.r * 2, height: p.r * 1.2)
            let shell = base.insetBy(dx: -7, dy: -5).offsetBy(dx: 0, dy: -2)
            blob(&ctx, Path(ellipseIn: shell), accent)
            if !silhouette {
                for dx in [-0.3, 0.3] as [CGFloat] {
                    var l = Path(); l.move(to: CGPoint(x: shell.midX + shell.width * dx, y: shell.minY + 4))
                    l.addLine(to: CGPoint(x: shell.midX + shell.width * dx * 1.3, y: shell.minY + 12))
                    ctx.stroke(l, with: .color(Self.ink.opacity(0.5)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                }
            }
        case .spikes:
            for deg in [-58, -30, 0, 30, 58] as [CGFloat] {
                let a = rim(p, deg - 13, 0.85), b = rim(p, deg + 13, 0.85), tip = rim(p, deg, 1.45)
                var s = Path(); s.move(to: a); s.addLine(to: tip); s.addLine(to: b); s.closeSubpath()
                blob(&ctx, s, accent)
            }
        case .wings, .bigWings:
            if look.body != .bird { drawWings(&ctx, p, front: false) }
        case .crystals:
            let base = p.torso ?? CGRect(x: p.head.x - p.r, y: p.head.y, width: p.r * 2, height: p.r)
            for (dx, h, lean) in [(-0.42, 20, -0.5), (-0.16, 26, -0.15), (0.2, 24, 0.2), (0.44, 18, 0.55)] as [(CGFloat, CGFloat, CGFloat)] {
                let bx = base.midX + base.width * dx, by = base.minY + 6
                var c = Path(); c.move(to: CGPoint(x: bx - 4, y: by))
                c.addLine(to: CGPoint(x: bx - 4 + lean * h * 0.6, y: by - h * 0.7))
                c.addLine(to: CGPoint(x: bx + lean * h * 0.6, y: by - h))
                c.addLine(to: CGPoint(x: bx + 4 + lean * h * 0.6, y: by - h * 0.7))
                c.addLine(to: CGPoint(x: bx + 4, y: by)); c.closeSubpath()
                blob(&ctx, c, accent)
            }
        }
    }

    private func drawWings(_ ctx: inout GraphicsContext, _ p: Plan, front: Bool) {
        let big = look.back == .bigWings
        let t = p.torso ?? CGRect(x: p.head.x - p.r * 0.8, y: p.head.y - p.r * 0.2, width: p.r * 1.6, height: p.r)
        for side in [-1, 1] as [CGFloat] {
            let root = CGPoint(x: t.midX + side * t.width * (front ? 0.42 : 0.3), y: t.minY + (front ? 12 : 6))
            let span: CGFloat = front ? 14 : (big ? 34 : 22), lift: CGFloat = front ? -2 : (big ? 26 : 16)
            let tip = CGPoint(x: root.x + side * span, y: root.y - lift)
            let low = CGPoint(x: root.x + side * 3, y: root.y + (front ? 22 : (big ? 24 : 18)))
            var w = Path(); w.move(to: root)
            w.addQuadCurve(to: tip, control: CGPoint(x: root.x + side * span * 0.3, y: tip.y - 4))
            if front {
                w.addQuadCurve(to: low, control: CGPoint(x: tip.x + side * 2, y: low.y))
            } else {
                // Scalloped trailing edge.
                let m1 = CGPoint(x: tip.x - side * span * 0.25, y: tip.y + (low.y - tip.y) * 0.45)
                let m2 = CGPoint(x: tip.x - side * span * 0.6, y: tip.y + (low.y - tip.y) * 0.75)
                w.addQuadCurve(to: m1, control: CGPoint(x: tip.x + side * 2, y: m1.y - 2))
                w.addQuadCurve(to: m2, control: CGPoint(x: m1.x + side * 1, y: m2.y - 1))
                w.addQuadCurve(to: low, control: CGPoint(x: m2.x, y: low.y))
            }
            w.closeSubpath()
            blob(&ctx, w, accent)
        }
    }

    // MARK: Shapes

    private func leaf(_ ctx: inout GraphicsContext, from a: CGPoint, to b: CGPoint, width: CGFloat, color: Color) {
        let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        let dx = b.x - a.x, dy = b.y - a.y, len = max(sqrt(dx * dx + dy * dy), 0.01)
        let nx = -dy / len * width / 2, ny = dx / len * width / 2
        var l = Path(); l.move(to: a)
        l.addQuadCurve(to: b, control: CGPoint(x: mid.x + nx * 1.6, y: mid.y + ny * 1.6))
        l.addQuadCurve(to: a, control: CGPoint(x: mid.x - nx * 1.6, y: mid.y - ny * 1.6))
        blob(&ctx, l, color)
        guard !silhouette else { return }
        var rib = Path(); rib.move(to: a); rib.addLine(to: CGPoint(x: a.x + dx * 0.75, y: a.y + dy * 0.75))
        ctx.stroke(rib, with: .color(Self.ink.opacity(0.45)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
    }

    private func flame(_ ctx: inout GraphicsContext, base: CGPoint, height: CGFloat, width: CGFloat, lean: CGFloat) {
        func shape(_ h: CGFloat, _ w: CGFloat) -> Path {
            let tip = CGPoint(x: base.x + h * lean, y: base.y - h)
            var f = Path(); f.move(to: CGPoint(x: base.x - w / 2, y: base.y))
            f.addQuadCurve(to: tip, control: CGPoint(x: base.x - w * 0.6, y: base.y - h * 0.7))
            f.addQuadCurve(to: CGPoint(x: base.x + w * 0.2, y: base.y - h * 0.45), control: CGPoint(x: tip.x + w * 0.15, y: base.y - h * 0.6))
            f.addQuadCurve(to: CGPoint(x: base.x + w * 0.38, y: base.y - h * 0.68), control: CGPoint(x: base.x + w * 0.46, y: base.y - h * 0.5))
            f.addQuadCurve(to: CGPoint(x: base.x + w / 2, y: base.y), control: CGPoint(x: base.x + w * 0.72, y: base.y - h * 0.3))
            f.addQuadCurve(to: CGPoint(x: base.x - w / 2, y: base.y), control: CGPoint(x: base.x, y: base.y + w * 0.35))
            return f
        }
        blob(&ctx, shape(height, width), accent)
        if !silhouette { ctx.fill(shape(height * 0.55, width * 0.5), with: .color(glow)) }
    }

    private func star(_ ctx: inout GraphicsContext, center c: CGPoint, r: CGFloat, color: Color) {
        var s = Path()
        for i in 0..<10 {
            let a = CGFloat(i) * .pi / 5 - .pi / 2, rr = i % 2 == 0 ? r : r * 0.45
            let pt = CGPoint(x: c.x + rr * cos(a), y: c.y + rr * sin(a))
            if i == 0 { s.move(to: pt) } else { s.addLine(to: pt) }
        }
        s.closeSubpath()
        blob(&ctx, s, color)
    }
}
