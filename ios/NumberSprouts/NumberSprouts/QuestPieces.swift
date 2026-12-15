//  QuestPieces.swift — the parts the quest screens share: element chips, the
//  Star Jar, each region's battle backdrop, the Beast Book and the scene where
//  a buddy changes form.

import SwiftUI

extension Land {
    var sky: [Color] {
        switch self {
        case .meadow: return [Color(rgb: 0x9FD8FF), Color(rgb: 0xE4F6FF)]
        case .snow: return [Color(rgb: 0xB9CFEA), Color(rgb: 0xEEF4FB)]
        case .storm: return [Color(rgb: 0x4E5A84), Color(rgb: 0x98A3C6)]
        }
    }
    var ground: Color {
        switch self {
        case .meadow: return Color(rgb: 0x8FCB6A)
        case .snow: return Color(rgb: 0xF7FAFD)
        case .storm: return Color(rgb: 0x6D7F62)
        }
    }
    var pad: Color {
        switch self {
        case .meadow: return Color(rgb: 0x77B556)
        case .snow: return Color(rgb: 0xCFE2F2)
        case .storm: return Color(rgb: 0x56684D)
        }
    }
    var accent: Color {
        switch self {
        case .meadow: return Color(rgb: 0x2E9E5B)
        case .snow: return Color(rgb: 0x3F93C9)
        case .storm: return Color(rgb: 0x6A55C2)
        }
    }
    var symbol: String {
        switch self {
        case .meadow: return "star.fill"
        case .snow: return "bell.fill"
        case .storm: return "crown.fill"
        }
    }
}

/// Fire, Water, Leaf…: its symbol and name on its colour.
struct ElementChip: View {
    let element: Element
    var small = false
    var body: some View {
        Label(element.name, systemImage: element.symbol)
            .font(Theme.round(small ? 12 : 14, .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, small ? 7 : 10).padding(.vertical, small ? 3 : 5)
            .background(element.color, in: Capsule())
            .accessibilityLabel("\(element.name) element")
    }
}

/// The jar a beast is caught in: glass, a gold lid, a star inside.
struct StarJar: View {
    var size: CGFloat = 44
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(Color(rgb: 0xCFEFFF).opacity(0.85))
                .overlay(RoundedRectangle(cornerRadius: size * 0.22).stroke(Color(rgb: 0x2A2335), lineWidth: size * 0.06))
                .frame(width: size * 0.78, height: size * 0.78)
                .offset(y: size * 0.1)
            RoundedRectangle(cornerRadius: size * 0.08)
                .fill(Color(rgb: 0xFFC83D))
                .overlay(RoundedRectangle(cornerRadius: size * 0.08).stroke(Color(rgb: 0x2A2335), lineWidth: size * 0.06))
                .frame(width: size * 0.62, height: size * 0.2)
                .offset(y: -size * 0.33)
            Image(systemName: "star.fill").font(.system(size: size * 0.34, weight: .bold)).foregroundStyle(Color(rgb: 0xFFC83D))
                .offset(y: size * 0.1)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Sky, ground and two pads for the beasts to stand on, by region.
struct ArenaBackdrop: View {
    let region: Land
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .linearGradient(Gradient(colors: region.sky), startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.6)))
            switch region {
            case .meadow:
                ctx.fill(Path(ellipseIn: CGRect(x: w * 0.06, y: h * 0.06, width: 46, height: 46)), with: .color(Color(rgb: 0xFFE07A)))
                for (x, y, s) in [(0.3, 0.12, 1.0), (0.62, 0.06, 0.8)] as [(CGFloat, CGFloat, CGFloat)] { cloud(&ctx, x * w, y * h, s, .white.opacity(0.9)) }
            case .snow:
                for (x, y, s) in [(0.22, 0.08, 0.9), (0.7, 0.14, 0.7)] as [(CGFloat, CGFloat, CGFloat)] { cloud(&ctx, x * w, y * h, s, .white.opacity(0.85)) }
                for i in 0..<26 {
                    let x = CGFloat((i * 73) % 100) / 100 * w, y = CGFloat((i * 37) % 100) / 100 * h * 0.62
                    ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 4, height: 4)), with: .color(.white.opacity(0.9)))
                }
            case .storm:
                for (x, y, s) in [(0.15, 0.08, 1.1), (0.5, 0.03, 1.3), (0.82, 0.1, 1.0)] as [(CGFloat, CGFloat, CGFloat)] {
                    cloud(&ctx, x * w, y * h, s, Color(rgb: 0x3B4466).opacity(0.9))
                }
                var bolt = Path()
                bolt.addLines([CGPoint(x: w * 0.55, y: h * 0.14), CGPoint(x: w * 0.51, y: h * 0.27), CGPoint(x: w * 0.545, y: h * 0.27),
                               CGPoint(x: w * 0.5, y: h * 0.4), CGPoint(x: w * 0.58, y: h * 0.24), CGPoint(x: w * 0.545, y: h * 0.24)])
                bolt.closeSubpath()
                ctx.fill(bolt, with: .color(Color(rgb: 0xFFE14D).opacity(0.85)))
            }
            var hill = Path()
            hill.move(to: CGPoint(x: 0, y: h * 0.62))
            hill.addQuadCurve(to: CGPoint(x: w, y: h * 0.56), control: CGPoint(x: w * 0.5, y: h * 0.5))
            hill.addLine(to: CGPoint(x: w, y: h)); hill.addLine(to: CGPoint(x: 0, y: h)); hill.closeSubpath()
            ctx.fill(hill, with: .color(region.ground))
            // Pads under the foe (top right) and the buddy (bottom left).
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.56, y: h * 0.5, width: w * 0.36, height: 26)), with: .color(region.pad))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.04, y: h * 0.84, width: w * 0.4, height: 28)), with: .color(region.pad))
        }
        .accessibilityHidden(true)
    }

    private func cloud(_ ctx: inout GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ c: Color) {
        for (dx, dy, r) in [(0, 8, 14), (14, 0, 18), (32, 6, 14), (16, 12, 14)] as [(CGFloat, CGFloat, CGFloat)] {
            ctx.fill(Path(ellipseIn: CGRect(x: x + dx * s, y: y + dy * s, width: r * 2 * s, height: r * 1.6 * s)), with: .color(c))
        }
    }
}

// MARK: - Beast Book

struct BeastBook: View {
    @EnvironmentObject private var model: AppModel
    @State private var open: Species?

    private var save: QuestSave { model.current?.quest ?? QuestSave() }

    /// Caught: the line is on the team and has grown to (or past) this form.
    private func caught(_ s: Species) -> Bool { save.owns(s.line) && save.form(s.line).stage >= s.stage }

    var body: some View {
        let count = Beasts.all.filter(caught).count
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Caught \(count) of \(Beasts.all.count). Tap a beast to see it, or to take it on the quest.")
                    .font(Theme.round(16, .semibold)).foregroundStyle(Theme.muted)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                    ForEach(Beasts.all) { s in cell(s) }
                }
            }
            .padding(.bottom, 24)
        }
        .sheet(item: $open) { s in BeastDetail(species: s).environmentObject(model) }
    }

    private func cell(_ s: Species) -> some View {
        let got = caught(s), met = save.seen.contains(s.id)
        let isBuddy = save.buddy == s.line && save.form(s.line).id == s.id
        return Button { if got || met { open = s; Haptics.tick() } } label: {
            VStack(spacing: 2) {
                BeastArt(look: s.look, silhouette: !got && !met)
                    .opacity(got || !met ? 1 : 0.45)
                    .frame(height: 86)
                Text(got || met ? s.name : "???").font(Theme.round(14)).foregroundStyle(Theme.text).lineLimit(1).minimumScaleFactor(0.7)
                if isBuddy {
                    Text("Buddy · Lv \(save.level(s.line))").font(Theme.round(11, .bold)).foregroundStyle(Theme.sprout)
                } else if got && save.form(s.line).id == s.id {
                    Text("Lv \(save.level(s.line))").font(Theme.round(11, .bold)).foregroundStyle(Theme.muted)
                } else {
                    Text(got ? "Caught" : met ? "Seen" : " ").font(Theme.round(11, .bold)).foregroundStyle(Theme.muted)
                }
            }
            .padding(6)
            .frame(maxWidth: .infinity)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(isBuddy ? Theme.sprout : Theme.border, lineWidth: isBuddy ? 3 : 2))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(got ? "\(s.name), caught" : met ? "\(s.name), seen" : "Not found yet")
    }
}

extension Species: Equatable {
    static func == (a: Species, b: Species) -> Bool { a.id == b.id }
}

private struct BeastDetail: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    let species: Species

    var body: some View {
        let save = model.current?.quest ?? QuestSave()
        let owned = save.owns(species.line) && save.form(species.line).stage >= species.stage
        let current = save.form(species.line)
        let isBuddy = save.buddy == species.line
        let line = Beasts.line(species.line), levels = Beasts.evolveLevels(species.line)
        ScrollView {
            VStack(spacing: 14) {
                BeastArt(look: species.look).frame(width: 220, height: 220)
                Text(species.name).font(Theme.round(34)).foregroundStyle(Theme.text)
                Text("A \(species.kind).").font(Theme.round(18, .semibold)).foregroundStyle(Theme.muted)
                ElementChip(element: species.element)
                let strong = species.element.strongAgainst.map(\.name).joined(separator: " and ")
                Text("Super strong against \(strong).").font(Theme.round(16, .semibold)).foregroundStyle(Theme.muted)
                Text("Moves: \(species.moves.joined(separator: ", "))").font(Theme.round(16, .semibold)).foregroundStyle(Theme.muted)
                if line.count > 1 {
                    HStack(spacing: 6) {
                        ForEach(Array(line.enumerated()), id: \.element.id) { i, s in
                            if i > 0 {
                                VStack(spacing: 0) {
                                    Image(systemName: "arrow.right").font(.system(size: 14, weight: .bold))
                                    Text("Lv \(levels[i - 1])").font(Theme.round(11, .bold))
                                }.foregroundStyle(Theme.muted)
                            }
                            let shown = save.seen.contains(s.id) || (save.owns(s.line) && current.stage >= s.stage)
                            VStack(spacing: 0) {
                                BeastArt(look: s.look, silhouette: !shown).frame(width: 64, height: 64)
                                Text(shown ? s.name : "???").font(Theme.round(12, .bold)).foregroundStyle(Theme.text)
                            }
                        }
                    }
                    .padding(10)
                    .background(Theme.bg, in: RoundedRectangle(cornerRadius: 18))
                }
                if owned {
                    Text("Your \(current.name) is level \(save.level(species.line)).").font(Theme.round(18)).foregroundStyle(Theme.text)
                    if isBuddy {
                        Label("On the quest with you", systemImage: "checkmark.circle.fill").font(Theme.round(18, .bold)).foregroundStyle(Theme.sprout)
                    } else {
                        Button {
                            model.saveQuest { $0.buddy = species.line }; Haptics.right(); dismiss()
                        } label: { Label("Take \(current.name) on the quest", systemImage: "figure.walk") }
                        .buttonStyle(BigButtonStyle())
                    }
                }
                Button("Close") { dismiss() }.buttonStyle(SoftButtonStyle())
            }
            .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
    }
}

// MARK: - Changing form

/// "What's happening?" The buddy glows, flashes, and comes out as its next form.
struct EvolveView: View {
    let from: Species
    let to: Species
    let done: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var changed = false
    @State private var glow = false
    @State private var bursts = 0

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 0)
            ZStack {
                Circle().fill(Theme.star.opacity(glow ? 0.55 : 0.15)).frame(width: 250, height: 250).blur(radius: 20)
                BeastArt(look: changed ? to.look : from.look)
                    .frame(width: 230, height: 230)
                    .brightness(glow && !changed ? 0.85 : 0)
                    .scaleEffect(glow && !changed ? 1.08 : 1)
                    .id(changed)
                    .transition(.scale.combined(with: .opacity))
            }
            Text(changed ? "\(from.name) grew into \(to.name)!" : "What's happening? \(from.name) is changing!")
                .font(Theme.round(28)).foregroundStyle(Theme.text).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if changed { ElementChip(element: to.element) }
            Spacer(minLength: 0)
            Button(action: done) { Label("Wow!", systemImage: "sparkles") }
                .buttonStyle(BigButtonStyle())
                .opacity(changed ? 1 : 0)
                .disabled(!changed)
        }
        .padding(.bottom, 16)
        .overlay { if !reduceMotion { Burst(trigger: bursts).allowsHitTesting(false) } }
        .onAppear {
            Haptics.tick()
            if reduceMotion { changed = true; return }
            withAnimation(.easeInOut(duration: 0.3).repeatCount(7, autoreverses: true)) { glow = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { changed = true; glow = false }
                bursts += 1; Haptics.right()
            }
        }
    }
}
