//  QuestView.swift — Math Quest: pick a buddy, follow the map through three
//  chapters, read a little story at each stop, then battle. Tall grass in each
//  chapter has wild beasts to beat and catch; the Beast Book shows them all.
//  The foe stands top right, the buddy bottom left; a move lunges, its blast
//  flies across, and the one it hits shakes and flashes. Nothing here ever ends
//  the quest. Logic lives in Quest.swift.

import SwiftUI

struct QuestView: View {
    @EnvironmentObject private var model: AppModel

    enum After: Equatable { case map, finale(Int) }
    enum Stage: Equatable {
        case map, book
        case story(Int, page: Int)
        case battle(Int)
        case wild(String, chapter: Int, key: Int)
        case evolve(from: String, to: String, then: After)
        case finale(Int)
    }

    @State private var stage: Stage = .map
    @State private var chapter: Int?
    @State private var banner: String?
    @State private var wilds = 0

    private var save: QuestSave { model.current?.quest ?? QuestSave() }
    private var shownChapter: Int { chapter ?? min(save.cleared / Quest.stopsPerChapter, Quest.chapters.count - 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                CircleButton(symbol: stage == .map ? "chevron.left" : "map.fill", label: stage == .map ? "Home" : "Map") {
                    if stage == .map { model.screen = .home } else { stage = .map }
                }
                Text(title).font(Theme.round(26)).foregroundStyle(Theme.text).lineLimit(1).minimumScaleFactor(0.6)
                Spacer()
                PlayerBadge()
            }
            if let buddy = save.buddy {
                let form = save.form(buddy), level = save.level(buddy)
                switch stage {
                case .map: map(form)
                case .book: BeastBook()
                case .story(let i, let page): story(Quest.stops[i], page: page, buddy: form)
                case .battle(let i):
                    BattleView(battle: Battle(stop: Quest.stops[i], buddy: form, level: level), region: Quest.chapters[Quest.stops[i].chapter].region) {
                        storyDone(i, $0)
                    }.id(i)
                case .wild(let id, let ch, let key):
                    BattleView(battle: Battle(wild: Beasts.species(id)!, chapter: Quest.chapters[ch], catchable: !save.owns(Beasts.species(id)!.line),
                                              buddy: form, level: level), region: Quest.chapters[ch].region) {
                        wildDone(id, $0)
                    }.id(key)
                case .evolve(let from, let to, let then):
                    EvolveView(from: Beasts.species(from)!, to: Beasts.species(to)!) { go(then) }
                case .finale(let ch): finale(ch)
                }
            } else {
                picker
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .animation(.easeInOut(duration: 0.25), value: stage)
        #if DEBUG
        .onAppear {
            switch ProcessInfo.processInfo.environment["NS_STAGE"] {
            case "book": stage = .book
            case "story": stage = .story(8, page: 1)
            case "battle": stage = .battle(8)
            case "wild": stage = .wild("bubbloo", chapter: 1, key: 99)
            case "evolve": stage = .evolve(from: "flarefox", to: "solarvix", then: .map)
            case "finale": stage = .finale(0)
            default: break
            }
        }
        #endif
    }

    private var title: String {
        switch stage {
        case .map, .finale, .evolve: return "Math Quest"
        case .book: return "Beast Book"
        case .story(let i, _), .battle(let i): return Quest.stops[i].place
        case .wild: return "Tall grass"
        }
    }

    // MARK: After a battle

    private func storyDone(_ i: Int, _ outcome: BattleView.Outcome) {
        guard outcome == .won else { stage = .map; return }
        let stop = Quest.stops[i]
        var growth: QuestSave.Growth?
        model.saveQuest { q in
            q.cleared = max(q.cleared, i + 1)
            q.add(stop.foe)
            growth = q.grow(by: stop.reward)
        }
        let last = (i + 1) % Quest.stopsPerChapter == 0
        grew(growth, then: last ? .finale(stop.chapter) : .map)
    }

    private func wildDone(_ id: String, _ outcome: BattleView.Outcome) {
        guard outcome != .lost else { stage = .map; return }
        var growth: QuestSave.Growth?
        model.saveQuest { q in
            if outcome == .caught { q.add(id) }
            growth = q.grow(by: 1)
        }
        grew(growth, then: .map)
    }

    private func grew(_ g: QuestSave.Growth?, then: After) {
        if let g, g.from != g.to {
            stage = .evolve(from: g.from, to: g.to, then: then)
            return
        }
        if let g, g.leveledUp, let name = Beasts.species(g.to)?.name { banner = "\(name) grew to level \(g.level)!" }
        go(then)
    }

    private func go(_ after: After) {
        switch after {
        case .map: stage = .map
        case .finale(let ch): stage = .finale(ch)
        }
    }

    private func enterGrass(_ ch: Int) {
        let pool = Quest.chapters[ch].wild.filter { $0 != save.buddy }
        guard let id = pool.randomElement() else { return }
        model.saveQuest { $0.seen.insert(id) }
        wilds += 1; banner = nil
        stage = .wild(id, chapter: ch, key: wilds)
        Haptics.tick()
    }

    // MARK: Pick a buddy

    private var picker: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Pick a buddy to go on the quest with you! It grows as you win.").font(Theme.round(20, .bold)).foregroundStyle(Theme.muted)
                ForEach(Beasts.starters.compactMap(Beasts.species)) { b in
                    Button {
                        model.saveQuest { $0.buddy = b.line; $0.add(b.id) }; stage = .map; Haptics.right()
                    } label: {
                        HStack(spacing: 14) {
                            BeastArt(look: b.look).frame(width: 96, height: 96)
                                .background(Theme.bg, in: RoundedRectangle(cornerRadius: 22))
                            VStack(alignment: .leading, spacing: 6) {
                                Text(b.name).font(Theme.round(24)).foregroundStyle(Theme.text)
                                ElementChip(element: b.element, small: true)
                                Text("A \(b.kind). Moves: \(b.moves.joined(separator: ", "))").font(Theme.round(14, .semibold)).foregroundStyle(Theme.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.card, in: RoundedRectangle(cornerRadius: 26))
                        .overlay(RoundedRectangle(cornerRadius: 26).stroke(Theme.border, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 20)
        }
    }

    // MARK: Map

    private func map(_ buddy: Species) -> some View {
        let ch = Quest.chapters[shownChapter]
        let open = Quest.open(ch.id, cleared: save.cleared)
        return ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                buddyCard(buddy)
                if let banner {
                    Label(banner, systemImage: "arrow.up.circle.fill")
                        .font(Theme.round(17, .bold)).foregroundStyle(Theme.sprout)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.sprout.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                }
                chapterTabs
                chapterBanner(ch, open: open)
                if open { grassTile(ch) }
                ForEach(ch.stops) { s in stopRow(s) }
            }
            .padding(.bottom, 20)
        }
    }

    private func buddyCard(_ b: Species) -> some View {
        let level = save.level(b.line)
        let next = Beasts.evolveLevels(b.line).first { $0 > level }
        let nextForm = next.map { Beasts.form(b.line, level: $0) }
        let caught = Beasts.all.filter { save.owns($0.line) && save.form($0.line).stage >= $0.stage }.count
        return HStack(spacing: 12) {
            BeastArt(look: b.look).frame(width: 78, height: 78)
                .background(Theme.bg, in: RoundedRectangle(cornerRadius: 20))
            VStack(alignment: .leading, spacing: 4) {
                Text("\(b.name) · Lv \(level)").font(Theme.round(20)).foregroundStyle(Theme.text).lineLimit(1).minimumScaleFactor(0.7)
                ElementChip(element: b.element, small: true)
                if let next, let nextForm {
                    Text(save.seen.contains(nextForm.id) ? "Grows into \(nextForm.name) at Lv \(next)" : "Changes at Lv \(next)…")
                        .font(Theme.round(13, .semibold)).foregroundStyle(Theme.muted)
                }
            }
            Spacer(minLength: 0)
            Button { stage = .book; banner = nil; Haptics.tick() } label: {
                VStack(spacing: 2) {
                    Image(systemName: "book.closed.fill").font(.system(size: 24, weight: .bold))
                    Text("\(caught)/\(Beasts.all.count)").font(Theme.round(13, .bold))
                }
                .foregroundStyle(Theme.onColor)
                .frame(width: 66, height: 66)
                .background(Theme.sprout, in: RoundedRectangle(cornerRadius: 18))
            }
            .accessibilityLabel("Beast Book, \(caught) caught")
        }
        .padding(12)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.border, lineWidth: 2))
    }

    private var chapterTabs: some View {
        HStack(spacing: 8) {
            ForEach(Quest.chapters) { c in
                let on = c.id == shownChapter, open = Quest.open(c.id, cleared: save.cleared)
                Button { chapter = c.id; Haptics.tick() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: open ? c.region.symbol : "lock.fill").font(.system(size: 14, weight: .bold))
                        Text("Chapter \(c.id + 1)").font(Theme.round(15, .bold)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(on ? Theme.onColor : Theme.text)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(on ? c.region.accent : Theme.card, in: Capsule())
                    .overlay(Capsule().stroke(on ? c.region.accent : Theme.border, lineWidth: 2))
                    .opacity(open ? 1 : 0.6)
                }
                .accessibilityLabel("Chapter \(c.id + 1), \(c.title)\(open ? "" : ", locked")")
            }
        }
    }

    private func chapterBanner(_ c: Chapter, open: Bool) -> some View {
        let boss = c.stops.last!.species
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(c.landName.uppercased()).font(Theme.round(13, .bold)).foregroundStyle(.white.opacity(0.85))
                Text(c.title).font(Theme.round(26)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.7)
                Text(open ? (save.cleared >= (c.id + 1) * Quest.stopsPerChapter ? "Finished! Battle again anytime." : "\(min(max(save.cleared - c.id * Quest.stopsPerChapter, 0), 6)) of 6 stops")
                     : "Finish Chapter \(c.id) to get here")
                    .font(Theme.round(14, .semibold)).foregroundStyle(.white.opacity(0.9))
            }
            Spacer(minLength: 0)
            BeastArt(look: boss.look, silhouette: !save.seen.contains(boss.id)).frame(width: 86, height: 86)
        }
        .padding(16)
        .background(LinearGradient(colors: [c.region.accent, c.region.accent.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 24))
    }

    private func grassTile(_ c: Chapter) -> some View {
        Button { enterGrass(c.id) } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "leaf.fill").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.sprout)
                    Text("Tall grass").font(Theme.round(22)).foregroundStyle(Theme.text)
                    Spacer()
                    Text("Explore").font(Theme.round(16)).foregroundStyle(Theme.onColor)
                        .padding(.horizontal, 14).padding(.vertical, 8).background(Theme.sprout, in: Capsule())
                }
                Text("Wild beasts hide here. Beat one, then catch it in a Star Jar!").font(Theme.round(15, .semibold)).foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 42), spacing: 2)], spacing: 2) {
                    ForEach(c.wild.filter { $0 != save.buddy }, id: \.self) { id in
                        let s = Beasts.species(id)!
                        BeastArt(look: s.look, silhouette: !save.seen.contains(id)).frame(width: 42, height: 42)
                            .overlay(alignment: .bottomTrailing) {
                                if save.owns(s.line) { Image(systemName: "checkmark.circle.fill").font(.system(size: 14)).foregroundStyle(Theme.sprout) }
                            }
                    }
                }
            }
            .padding(14)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.sprout.opacity(0.6), lineWidth: 2))
        }
        .buttonStyle(.plain)
    }

    private func stopRow(_ s: QuestStop) -> some View {
        let open = s.id <= save.cleared, beaten = s.id < save.cleared, next = s.id == save.cleared
        let foe = s.species
        return Button { stage = .story(s.id, page: 0); banner = nil; Haptics.tick() } label: {
            HStack(spacing: 12) {
                BeastArt(look: foe.look, silhouette: !open).frame(width: 62, height: 62)
                    .background(Theme.bg, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(s.id % Quest.stopsPerChapter + 1). \(s.place)").font(Theme.round(19)).foregroundStyle(Theme.text)
                    Text(!open ? "Win the last battle to get here" : s.boss ? "BOSS: \(foe.name)" : foe.name)
                        .font(Theme.round(15, .bold)).foregroundStyle(s.boss && open ? Theme.odd : Theme.muted)
                }
                Spacer(minLength: 0)
                if beaten { Image(systemName: "checkmark.circle.fill").font(.system(size: 28)).foregroundStyle(Theme.sprout) }
                else if next { Text("GO").font(Theme.round(17)).foregroundStyle(Theme.onColor).padding(.horizontal, 14).padding(.vertical, 8).background(Theme.sprout, in: Capsule()) }
                else { Image(systemName: "lock.fill").font(.system(size: 20)).foregroundStyle(Theme.muted) }
            }
            .padding(10)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(next ? Theme.sprout : Theme.border, lineWidth: next ? 3 : 2))
            .opacity(open ? 1 : 0.6)
        }
        .buttonStyle(.plain)
        .disabled(!open)
    }

    // MARK: Story

    private func story(_ s: QuestStop, page: Int, buddy: Species) -> some View {
        let last = page >= s.story.count - 1
        let region = Quest.chapters[s.chapter].region
        return VStack(spacing: 18) {
            ZStack {
                ArenaBackdrop(region: region)
                HStack(alignment: .bottom) {
                    BeastArt(look: buddy.look).frame(width: 120, height: 120).scaleEffect(x: -1, y: 1)
                    Spacer()
                    BeastArt(look: s.species.look, silhouette: page == 0 && s.story.count > 1).frame(width: s.boss ? 150 : 120, height: s.boss ? 150 : 120)
                }
                .padding(.horizontal, 12)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 6)
            }
            .frame(height: 230)
            .clipShape(RoundedRectangle(cornerRadius: 26))
            Text(s.story[min(page, s.story.count - 1)].replacingOccurrences(of: "{buddy}", with: buddy.name))
                .font(Theme.round(23, .bold)).foregroundStyle(Theme.text).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .id(page)
                .transition(.opacity)
            Spacer(minLength: 0)
            Button {
                stage = last ? .battle(s.id) : .story(s.id, page: page + 1); Haptics.tick()
            } label: { Label(last ? (s.boss ? "Boss battle!" : "Battle!") : "Next", systemImage: last ? "bolt.fill" : "arrow.right") }
            .buttonStyle(BigButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 16)
    }

    // MARK: Finale

    private func finale(_ ch: Int) -> some View {
        let c = Quest.chapters[ch]
        let more = ch + 1 < Quest.chapters.count
        return ScrollView {
            VStack(spacing: 16) {
                Image(systemName: c.region.symbol).font(.system(size: 96, weight: .bold)).foregroundStyle(Theme.star)
                    .padding(.top, 10)
                Text(c.finale[0]).font(Theme.round(30)).foregroundStyle(Theme.text).multilineTextAlignment(.center)
                Text(c.finale[1]).font(Theme.round(18, .bold)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 4), spacing: 4) {
                    if let b = save.buddyForm { BeastArt(look: b.look).frame(height: 76) }
                    ForEach(c.stops) { s in BeastArt(look: s.species.look).frame(height: 76) }
                }
                if more {
                    Text("A new adventure is waiting: \(Quest.chapters[ch + 1].title)!").font(Theme.round(18)).foregroundStyle(Theme.sprout)
                        .multilineTextAlignment(.center)
                    Button { chapter = ch + 1; stage = .map } label: { Label("On to Chapter \(ch + 2)", systemImage: "arrow.right") }
                        .buttonStyle(BigButtonStyle())
                } else {
                    Text("You finished the whole quest! Catch every beast in the Beast Book.").font(Theme.round(18)).foregroundStyle(Theme.sprout)
                        .multilineTextAlignment(.center)
                }
                Button("Back to the map") { stage = .map }.buttonStyle(SoftButtonStyle())
            }
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Battle

struct BattleView: View {
    enum Outcome: Equatable { case won, lost, caught }

    @StateObject private var battle: Battle
    let region: Land
    let finish: (Outcome) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var foeLunge = false
    @State private var buddyLunge = false
    @State private var buddyDodge = false
    @State private var foeDodge = false
    @State private var foeShakes: CGFloat = 0
    @State private var buddyShakes: CGFloat = 0
    @State private var foeFlash = false
    @State private var buddyFlash = false
    @State private var shot: (emoji: String, fromFoe: Bool, hits: Bool)?
    @State private var shotOut = false
    @State private var jarOut = false
    @State private var throwing = false
    @State private var bursts = 0
    @State private var busy = false

    init(battle: @autoclosure @escaping () -> Battle, region: Land, finish: @escaping (Outcome) -> Void) {
        _battle = StateObject(wrappedValue: battle())
        self.region = region; self.finish = finish
    }

    var body: some View {
        VStack(spacing: 12) {
            arena
            messageBox
            controls
            Spacer(minLength: 0)
        }
        .padding(.bottom, 8)
        .overlay { if !reduceMotion { Burst(trigger: bursts).allowsHitTesting(false) } }
        .onChange(of: battle.phase) { p in
            if p == .won || p == .caught { bursts += 1; Haptics.right() }
        }
        #if DEBUG
        .onAppear { if ProcessInfo.processInfo.environment["NS_BEGIN"] != nil { battle.begin(); battle.answer(battle.problem.answer); battle.next() } }
        #endif
    }

    @ViewBuilder private var controls: some View {
        switch battle.phase {
        case .intro:
            Button { battle.begin(); Haptics.tick() } label: { Label("Fight!", systemImage: "bolt.fill") }.buttonStyle(BigButtonStyle())
        case .asking, .catching:
            answers
        case .result:
            Button { withAnimation { battle.next() } } label: { Label("Next", systemImage: "arrow.right") }.buttonStyle(BigButtonStyle()).disabled(busy)
        case .won:
            if battle.catchable {
                Button { battle.throwJar(); Haptics.tick() } label: { Label("Throw a Star Jar!", systemImage: "star.circle.fill") }
                    .buttonStyle(BigButtonStyle(color: Theme.star))
                Button("Let it go") { finish(.won) }.buttonStyle(SoftButtonStyle())
            } else {
                Button { finish(.won) } label: { Label("Onward!", systemImage: "flag.fill") }.buttonStyle(BigButtonStyle())
            }
        case .slipped:
            Button { battle.throwJar(); Haptics.tick() } label: { Label("Throw another jar!", systemImage: "star.circle.fill") }
                .buttonStyle(BigButtonStyle(color: Theme.star)).disabled(busy)
        case .caught:
            Button { finish(.caught) } label: { Label("Yay!", systemImage: "star.fill") }.buttonStyle(BigButtonStyle()).disabled(busy)
        case .fled:
            Button { finish(.won) } label: { Label("Back to the map", systemImage: "map.fill") }.buttonStyle(BigButtonStyle()).disabled(busy)
        case .lost:
            Button { battle.restart() } label: { Label("Rest and try again", systemImage: "arrow.counterclockwise") }.buttonStyle(BigButtonStyle())
            Button("Back to the map") { finish(.lost) }.buttonStyle(SoftButtonStyle())
        }
    }

    // MARK: Arena

    private var foeGone: Bool {
        switch battle.phase {
        case .won: return !battle.catchable
        case .caught, .fled: return true
        default: return false
        }
    }
    private var foeDizzy: Bool { [.won, .catching, .slipped].contains(battle.phase) && battle.catchable }

    private var arena: some View {
        GeometryReader { g in
            let foeAt = CGPoint(x: g.size.width * 0.74, y: g.size.height * 0.4)
            let buddyAt = CGPoint(x: g.size.width * 0.24, y: g.size.height * 0.74)
            let fled = battle.phase == .fled
            ZStack(alignment: .topLeading) {
                ArenaBackdrop(region: region)
                plate(name: battle.foe.name, sub: battle.boss ? "BOSS" : nil, element: battle.foe.element, hp: battle.foeHP, of: battle.foeMax, heart: false)
                    .position(x: g.size.width * 0.27, y: 40)
                plate(name: battle.buddy.name, sub: "Lv \(battle.level)", element: battle.buddy.element, hp: battle.buddyHP, of: Battle.hearts, heart: true)
                    .position(x: g.size.width * 0.73, y: g.size.height - 34)
                creature(battle.foe, size: battle.boss ? 150 : 124, flash: foeFlash)
                    .overlay(alignment: .top) { if foeDizzy { Text("💫").font(.system(size: 28)).offset(y: -4) } }
                    .scaleEffect(foeGone && !fled ? 0.15 : 1).opacity(foeGone ? 0 : 1)
                    .modifier(Shake(amount: 12, animatableData: foeShakes))
                    .offset(x: fled ? 260 : (foeLunge ? -36 : (foeDodge ? 40 : 0)), y: foeLunge ? 24 : (foeDodge ? -18 : 0))
                    .animation(.easeIn(duration: 0.5), value: foeGone)
                    .position(foeAt)
                creature(battle.buddy, size: 120, flash: buddyFlash)
                    .scaleEffect(x: -1, y: 1)                    // faces the foe
                    .modifier(Shake(amount: 12, animatableData: buddyShakes))
                    .offset(x: buddyLunge ? 36 : (buddyDodge ? -44 : 0), y: buddyLunge ? -24 : (buddyDodge ? -30 : 0))
                    .position(buddyAt)
                if let shot {
                    let from = shot.fromFoe ? foeAt : buddyAt
                    let to = shot.fromFoe ? buddyAt : foeAt
                    let miss = CGPoint(x: to.x + (shot.fromFoe ? -90 : 90), y: to.y - 70)
                    Text(shot.emoji).font(.system(size: 44))
                        .position(shotOut ? (shot.hits ? to : miss) : from)
                        .opacity(shotOut ? 0.9 : 0)
                        .scaleEffect(shotOut ? 1.3 : 0.6)
                }
                if throwing || battle.phase == .caught {
                    StarJar(size: 54)
                        .rotationEffect(.degrees(battle.phase == .caught ? (jarOut ? 8 : -8) : (jarOut ? 360 : 0)))
                        .position(jarOut || battle.phase == .caught ? CGPoint(x: foeAt.x, y: foeAt.y + 30) : buddyAt)
                }
            }
        }
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(battle.boss ? Theme.odd : Theme.border, lineWidth: battle.boss ? 3 : 2))
        .accessibilityElement()
        .accessibilityLabel("\(battle.foe.name) has \(battle.foeHP) of \(battle.foeMax) left. \(battle.buddy.name) has \(battle.buddyHP) hearts.")
    }

    private func creature(_ s: Species, size: CGFloat, flash: Bool) -> some View {
        BeastArt(look: s.look)
            .frame(width: size, height: size)
            .colorMultiply(flash ? Color(red: 1, green: 0.45, blue: 0.45) : .white)
    }

    private func plate(name: String, sub: String?, element: Element, hp: Int, of total: Int, heart: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: element.symbol).font(.system(size: 12, weight: .bold)).foregroundStyle(element.color)
                Text(name).font(Theme.round(16)).foregroundStyle(Theme.text).lineLimit(1).minimumScaleFactor(0.7)
                if let sub { Text(sub).font(Theme.round(12, .bold)).foregroundStyle(sub == "BOSS" ? Theme.odd : Theme.muted) }
            }
            HStack(spacing: 3) {
                ForEach(0..<total, id: \.self) { i in
                    Image(systemName: heart ? (i < hp ? "heart.fill" : "heart") : (i < hp ? "circle.fill" : "circle"))
                        .font(.system(size: heart ? 15 : 12, weight: .bold))
                        .foregroundStyle(i < hp ? (heart ? Color(red: 0.93, green: 0.3, blue: 0.35) : Theme.sprout) : Theme.muted.opacity(0.5))
                }
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Theme.card.opacity(0.92), in: RoundedRectangle(cornerRadius: 14))
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: hp)
    }

    // MARK: Words and answers

    private var messageBox: some View {
        VStack(spacing: 8) {
            Text(battle.message)
                .font(Theme.round(19, .bold)).foregroundStyle(Theme.text).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if battle.phase == .asking || battle.phase == .catching {
                Text("\(battle.problem.text) = ?").font(Theme.round(44))
                    .foregroundStyle(battle.phase == .catching ? Theme.star : battle.turn == .dodge ? Theme.odd : Theme.sprout)
                if battle.phase == .asking && battle.turn == .attack && battle.superStrong {
                    Text("\(battle.buddy.element.name) beats \(battle.foe.element.name): double hit!")
                        .font(Theme.round(14, .bold)).foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 4).background(battle.buddy.element.color, in: Capsule())
                }
            } else if battle.phase == .result(right: false) || battle.phase == .slipped || battle.phase == .fled {
                Text(battle.problem.trick).font(Theme.round(16, .semibold)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 96)
        .padding(.horizontal, 6)
        .animation(.easeInOut(duration: 0.2), value: battle.phase)
    }

    private var answers: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(battle.problem.options, id: \.self) { v in
                Button { pick(v) } label: {
                    Text("\(v)").font(Theme.round(34)).foregroundStyle(Theme.text)
                        .frame(maxWidth: .infinity, minHeight: 64)
                        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.border, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .disabled(busy)
            }
        }
    }

    private func pick(_ v: Int) {
        guard !busy else { return }
        if battle.phase == .catching { throwJar(v); return }
        let right = v == battle.problem.answer
        let foeTurn = battle.turn == .dodge
        let hits = foeTurn ? !right : right
        if reduceMotion { battle.answer(v); if right { Haptics.right() } else { Haptics.miss() }; return }
        busy = true
        Haptics.tick()
        shot = ((foeTurn ? battle.foe : battle.buddy).element.blast, foeTurn, hits)
        shotOut = false
        withAnimation(.easeOut(duration: 0.18)) { if foeTurn { foeLunge = true } else { buddyLunge = true } }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.easeOut(duration: 0.18)) { foeLunge = false; buddyLunge = false }
            if foeTurn && right { withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { buddyDodge = true } }
            if !foeTurn && !right { withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { foeDodge = true } }
            withAnimation(.easeIn(duration: 0.38)) { shotOut = true }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.58) {
            withAnimation { battle.answer(v) }
            shot = nil
            if hits {
                if foeTurn { buddyFlash = true; withAnimation(.linear(duration: 0.4)) { buddyShakes += 1 }; Haptics.miss() }
                else { foeFlash = true; withAnimation(.linear(duration: 0.4)) { foeShakes += 1 }; Haptics.right() }
            } else if right { Haptics.right() }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { buddyDodge = false; foeDodge = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
            foeFlash = false; buddyFlash = false; busy = false
        }
    }

    /// The jar flies over; then the beast is caught, pops out, or runs off.
    private func throwJar(_ v: Int) {
        if reduceMotion { withAnimation { battle.answer(v) }; return }
        busy = true; Haptics.tick()
        jarOut = false; throwing = true
        withAnimation(.easeOut(duration: 0.45)) { jarOut = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let right = withAnimation { battle.answer(v) }
            if right {
                withAnimation(.easeInOut(duration: 0.2).repeatCount(5, autoreverses: true)) { jarOut.toggle() }
            } else {
                throwing = false
                withAnimation(.linear(duration: 0.4)) { foeShakes += 1 }
                Haptics.miss()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { busy = false }
        }
    }
}
