//  Quest.swift — Math Quest: three chapters, eighteen stops, beasts to catch.
//
//  Chapter 1, "The Wishing Star": a sleepy dragon flew off with Sprout
//  Hollow's star. Chapter 2, "The Frozen Bell": the bell that brings spring to
//  Frostmere has frozen silent. Chapter 3, "The Storm Crown": a sky serpent
//  wears a crown that won't stop the storms. Six stops a chapter, two of them
//  bosses. Every chapter has tall grass where wild beasts hide; beat one, then
//  solve one more to catch it in a Star Jar. A beast beaten at a stop joins the
//  team. Wins grow the buddy, and buddies change form at set levels.
//  Nothing ends the quest: a tired buddy rests and tries again.

import Foundation

enum Land: Equatable { case meadow, snow, storm }

struct QuestStop: Identifiable, Equatable {
    let id: Int                // 0…17, in order
    let place: String
    let story: [String]        // "{buddy}" becomes the buddy's name
    let foe: String            // species id
    let hp: Int
    let boss: Bool
    let tier: QuestTier        // the buddy's attacks, and a regular foe's
    let bossTier: QuestTier?   // a boss's own attacks
    let win: String

    var chapter: Int { id / Quest.stopsPerChapter }
    var species: Species { Beasts.species(foe)! }
    /// Experience a win gives the buddy.
    var reward: Int { boss ? 3 : 2 }
}

struct Chapter: Identifiable, Equatable {
    let id: Int
    let title: String
    let landName: String
    let region: Land
    let wild: [String]         // species ids found in the tall grass
    let wildTiers: [QuestTier]
    let finale: [String]

    var stops: [QuestStop] { Array(Quest.stops[id * Quest.stopsPerChapter ..< (id + 1) * Quest.stopsPerChapter]) }
}

enum Quest {
    static let stopsPerChapter = 6

    static let chapters: [Chapter] = [
        Chapter(id: 0, title: "The Wishing Star", landName: "Sprout Hollow", region: .meadow,
                wild: ["zappip", "pebbit", "fluffin", "mossnail", "boghop", "hootle"], wildTiers: [.within10, .within20],
                finale: ["You brought the Wishing Star home!", "Sprout Hollow throws a party, and Smokewing comes too."]),
        Chapter(id: 1, title: "The Frozen Bell", landName: "Frostmere", region: .snow,
                wild: ["snowpip", "bubbloo", "glimmer", "shiverwing", "pebbit", "echo", "cinder", "puddles", "sprig"], wildTiers: [.within20, .to100],
                finale: ["The Frozen Bell rings again!", "Spring melts the snow, and Glacia hums along with the bell."]),
        Chapter(id: 2, title: "The Storm Crown", landName: "Thunder Isles", region: .storm,
                wild: ["cragcrab", "sparkfly", "fluffin", "zappip", "rocky", "glimmer", "cinder", "puddles", "sprig"], wildTiers: [.to100, .times],
                finale: ["The storms are over!", "Nimbusk takes off the Storm Crown and gives everyone a ride across the sky."]),
    ]

    static let stops: [QuestStop] = [
        // Chapter 1: The Wishing Star
        QuestStop(id: 0, place: "Sunny Meadow",
                  story: ["Oh no! The Wishing Star of Sprout Hollow is gone. A sleepy dragon flew off with it!",
                          "You and {buddy} set off to bring it home. The path starts in Sunny Meadow."],
                  foe: "boghop", hp: 3, boss: false, tier: .within10, bossTier: nil, win: "Bog Hopper hops over to join your team!"),
        QuestStop(id: 1, place: "Whisper Woods",
                  story: ["The trees whisper as you walk. Something is watching from a branch…"],
                  foe: "hootle", hp: 3, boss: false, tier: .within20, bossTier: nil, win: "Hootle points a wing toward the bridge and comes along."),
        QuestStop(id: 2, place: "Rumble Bridge",
                  story: ["A big bear blocks the bridge.",
                          "\"Nobody crosses Rumble Bridge without a BOSS BATTLE!\" says Grumble."],
                  foe: "grumble", hp: 4, boss: true, tier: .to100, bossTier: .bossA, win: "Grumble shares a honey snack and joins your team. Yum!"),
        QuestStop(id: 3, place: "Crystal Cave",
                  story: ["The cave sparkles in the dark. {buddy} hears a squeak above you…"],
                  foe: "echo", hp: 3, boss: false, tier: .to100, bossTier: nil, win: "Echo flutters down and lights the way out."),
        QuestStop(id: 4, place: "Windy Peak",
                  story: ["The wind blows hard on the mountain. A goat jumps onto the path!"],
                  foe: "rocky", hp: 3, boss: false, tier: .to100, bossTier: nil, win: "From the top you can see smoke. The dragon's den is close!"),
        QuestStop(id: 5, place: "Dragon's Den",
                  story: ["Smokewing the dragon is curled around the Wishing Star.",
                          "\"It's so SHINY,\" says Smokewing. \"Beat me in a BOSS BATTLE and it's yours!\""],
                  foe: "smokewing", hp: 5, boss: true, tier: .to100, bossTier: .bossB, win: "Smokewing gives back the Wishing Star, says sorry, and asks to be friends."),

        // Chapter 2: The Frozen Bell
        QuestStop(id: 6, place: "Snowy Trail",
                  story: ["A letter blows in on a cold wind: \"Help! The Frozen Bell won't ring, and spring can't come to Frostmere!\"",
                          "You and {buddy} follow the snowy trail north. Something small slides by on its belly…"],
                  foe: "snowpip", hp: 3, boss: false, tier: .within20, bossTier: nil, win: "Snowpip claps its flippers and slides along beside you."),
        QuestStop(id: 7, place: "Glass Lake",
                  story: ["The lake is frozen as clear as glass. Bubbles wobble up from under the ice!"],
                  foe: "bubbloo", hp: 3, boss: false, tier: .to100, bossTier: nil, win: "Bubbloo bobs along after you."),
        QuestStop(id: 8, place: "Icefall Gate",
                  story: ["A huge frozen waterfall blocks the way. Something big and furry stomps out.",
                          "\"BRRR! Only the strong pass Icefall Gate. BOSS BATTLE!\" roars Brrumble."],
                  foe: "brrumble", hp: 4, boss: true, tier: .to100, bossTier: .bossA, win: "Brrumble laughs a big snowy laugh and opens the gate."),
        QuestStop(id: 9, place: "Moonlit Pines",
                  story: ["The pines glow silver under the moon. A little light giggles and zips between the trees."],
                  foe: "glimmer", hp: 3, boss: false, tier: .times, bossTier: nil, win: "Glimmer twinkles and joins the team."),
        QuestStop(id: 10, place: "Frost Caves",
                  story: ["Inside the cave, snowflakes float UP. Soft wings flutter in the dark…"],
                  foe: "shiverwing", hp: 3, boss: false, tier: .to100, bossTier: nil, win: "Shiverwing shows you a tunnel to the Bell Tower."),
        QuestStop(id: 11, place: "Bell Tower",
                  story: ["At the top of the tower sits Glacia, the ice dragon queen, wrapped around the silent bell.",
                          "\"The bell is so loud. I just wanted a nap,\" yawns Glacia. \"Win a BOSS BATTLE and I'll let it ring.\""],
                  foe: "glacia", hp: 5, boss: true, tier: .times, bossTier: .bossB, win: "Glacia lets go of the bell. DING! She joins your team for the spring party."),

        // Chapter 3: The Storm Crown
        QuestStop(id: 12, place: "Breezy Shore",
                  story: ["Storms rumble over the Thunder Isles every single day. Nobody can fly, sail or have a picnic!",
                          "You and {buddy} land on Breezy Shore. A rock on the beach starts to walk…"],
                  foe: "cragcrab", hp: 3, boss: false, tier: .to100, bossTier: nil, win: "Cragcrab clicks its claws and joins you."),
        QuestStop(id: 13, place: "Glow Jungle",
                  story: ["The jungle is dark under the storm clouds, but little lights blink in the leaves."],
                  foe: "sparkfly", hp: 3, boss: false, tier: .times, bossTier: nil, win: "Sparkfly lights the path through the jungle."),
        QuestStop(id: 14, place: "Lightning Ridge",
                  story: ["Lightning cracks on the ridge. A stag with glowing horns stamps the ground.",
                          "\"The Storm Crown makes me strong!\" says Thunderhoof. \"BOSS BATTLE!\""],
                  foe: "thunderhoof", hp: 4, boss: true, tier: .to100, bossTier: .bossB, win: "Thunderhoof calms down and gives you a ride up the ridge."),
        QuestStop(id: 15, place: "Cloud Steps",
                  story: ["Steps made of cloud lead up into the sky. A grumpy cloud puffs in your face!"],
                  foe: "stormpuff", hp: 3, boss: false, tier: .times, bossTier: nil, win: "Stormpuff stops grumbling and floats along."),
        QuestStop(id: 16, place: "Moon Temple",
                  story: ["A quiet temple floats on a cloud. A purple light floats out to test you."],
                  foe: "duskwisp", hp: 4, boss: false, tier: .bossA, bossTier: nil, win: "Duskwisp bows and opens the door to the Sky Castle."),
        QuestStop(id: 17, place: "Sky Castle",
                  story: ["In the Sky Castle, Nimbusk the sky serpent coils around the room, wearing the Storm Crown.",
                          "\"I can't take it off!\" cries Nimbusk. \"Beat me in a BOSS BATTLE and maybe it will fall!\""],
                  foe: "nimbusk", hp: 5, boss: true, tier: .times, bossTier: .bossB, win: "The Storm Crown pops off! Nimbusk is so happy, it joins your team."),
    ]

    /// Which chapters a kid can play: the first, and each one after a finished chapter.
    static func open(_ chapter: Int, cleared: Int) -> Bool { cleared >= chapter * stopsPerChapter }
}

/// What a kid has done in the quest, kept on their profile.
struct QuestSave: Codable, Equatable {
    var buddy: String?               // line id of the beast that comes along
    var cleared = 0                  // stops won, in order
    var team: [String: Int] = [:]    // line id → experience
    var seen: Set<String> = []       // species met, for the Beast Book

    init(buddy: String? = nil, cleared: Int = 0, team: [String: Int] = [:], seen: Set<String> = []) {
        self.buddy = buddy; self.cleared = cleared; self.team = team; self.seen = seen
    }

    enum CodingKeys: String, CodingKey { case buddy, cleared, team, seen }

    /// Tolerant decoding. A save from before beasts (a buddy and a count of
    /// stops) becomes a team: the buddy with the experience of every win, and
    /// every beast already beaten.
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        buddy = try c.decodeIfPresent(String.self, forKey: .buddy)
        cleared = try c.decodeIfPresent(Int.self, forKey: .cleared) ?? 0
        seen = try c.decodeIfPresent(Set<String>.self, forKey: .seen) ?? []
        if let t = try c.decodeIfPresent([String: Int].self, forKey: .team) {
            team = t
        } else if let b = buddy {
            team[b] = Quest.stops.prefix(cleared).reduce(0) { $0 + $1.reward }
            for s in Quest.stops.prefix(cleared) { add(s.foe) }
            seen.insert(b)
        }
    }

    func xp(_ line: String) -> Int { team[line] ?? 0 }
    func level(_ line: String) -> Int { Beasts.level(xp: xp(line)) }
    func form(_ line: String) -> Species { Beasts.form(line, level: level(line)) }
    func owns(_ line: String) -> Bool { team[line] != nil }

    var buddyForm: Species? { buddy.map(form) }

    /// A beast joins: at least as grown as the form it was met in.
    mutating func add(_ speciesID: String) {
        guard let s = Beasts.species(speciesID) else { return }
        let levels = Beasts.evolveLevels(s.line)
        let needed = s.stage > 1 ? (levels[s.stage - 2] - 1) * 2 : 0
        team[s.line] = max(team[s.line] ?? 0, needed)
        seen.insert(s.id)
        seen.insert(form(s.line).id)
    }

    struct Growth: Equatable { var from: Species.ID; var to: Species.ID; var level: Int; var leveledUp: Bool }

    /// Experience for the buddy. Says whether it went up a level, or changed form.
    @discardableResult
    mutating func grow(by points: Int) -> Growth? {
        guard let b = buddy else { return nil }
        let before = form(b), oldLevel = level(b)
        team[b, default: 0] += points
        let after = form(b)
        seen.insert(after.id)
        return Growth(from: before.id, to: after.id, level: level(b), leveledUp: level(b) > oldLevel)
    }
}

// MARK: - one battle

/// Turns go foe, buddy, foe, buddy. On the foe's turn a right answer dodges and
/// a miss costs a heart; on the buddy's turn a right answer lands the move,
/// twice as hard if the buddy's element beats the foe's. Out of hearts is never
/// game over: the buddy rests and the battle starts again. A wild beast, once
/// beaten, can be caught: one problem per Star Jar, two jars.
final class Battle: ObservableObject {
    enum Turn { case dodge, attack }
    enum Phase: Equatable { case intro, asking, result(right: Bool), won, lost, catching, caught, slipped, fled }

    static let hearts = 4
    static let jars = 2

    let foe: Species
    let foeMax: Int
    let boss: Bool
    let wild: Bool
    let catchable: Bool
    let buddy: Species
    let level: Int
    let tier: QuestTier
    let bossTier: QuestTier?
    let winLine: String
    @Published private(set) var phase: Phase = .intro
    @Published private(set) var turn: Turn = .dodge
    @Published private(set) var foeHP: Int
    @Published private(set) var buddyHP = Battle.hearts
    @Published private(set) var problem: QuestProblem
    @Published private(set) var move = ""
    @Published private(set) var lastDamage = 0
    @Published private(set) var jarsUsed = 0
    private var turns = 0
    private let deal: (QuestTier) -> QuestProblem

    static func randomDeal(_ t: QuestTier) -> QuestProblem { var g = SystemRandomNumberGenerator(); return QuestMath.make(t, using: &g) }

    init(foe: Species, hp: Int, boss: Bool, wild: Bool, catchable: Bool, buddy: Species, level: Int,
         tier: QuestTier, bossTier: QuestTier?, winLine: String, deal: @escaping (QuestTier) -> QuestProblem = Battle.randomDeal) {
        self.foe = foe; foeMax = hp; self.boss = boss; self.wild = wild; self.catchable = catchable
        self.buddy = buddy; self.level = level; self.tier = tier; self.bossTier = bossTier; self.winLine = winLine
        self.deal = deal
        foeHP = hp
        problem = deal(tier)
    }

    convenience init(stop: QuestStop, buddy: Species, level: Int, deal: @escaping (QuestTier) -> QuestProblem = Battle.randomDeal) {
        self.init(foe: stop.species, hp: stop.hp, boss: stop.boss, wild: false, catchable: false, buddy: buddy, level: level,
                  tier: stop.tier, bossTier: stop.bossTier, winLine: stop.win, deal: deal)
    }

    /// A wild beast from a chapter's tall grass: quick to beat, then catchable if it's new.
    convenience init(wild: Species, chapter: Chapter, catchable: Bool, buddy: Species, level: Int,
                     deal: @escaping (QuestTier) -> QuestProblem = Battle.randomDeal) {
        var g = SystemRandomNumberGenerator()
        self.init(foe: wild, hp: 2, boss: false, wild: true, catchable: catchable, buddy: buddy, level: level,
                  tier: chapter.wildTiers.randomElement(using: &g) ?? .within10, bossTier: nil,
                  winLine: catchable ? "Quick, throw a Star Jar!" : "You already have one. It waves goodbye.", deal: deal)
    }

    var superStrong: Bool { buddy.element.beats(foe.element) }

    var message: String {
        let f = foe.name, b = buddy.name
        switch phase {
        case .intro: return boss ? "BOSS BATTLE! \(f) wants to fight!" : wild ? "A wild \(f) jumps out of the grass!" : "\(f) blocks the path!"
        case .asking: return turn == .dodge ? "\(f) used \(move)! Solve it to dodge!" : "Your turn! Solve it and \(b) uses \(move)!"
        case .result(let right):
            switch (turn, right) {
            case (.dodge, true): return "Dodged! \(b) jumped out of the way!"
            case (.dodge, false): return "Oof! \(move) hit \(b). It was \(problem.answer)."
            case (.attack, true):
                let strong = lastDamage > 1 ? " It's super strong!" : ""
                return foeHP == 0 ? "\(move) hits!\(strong) \(f) is all tuckered out!" : "\(move) hits \(f)!\(strong)"
            case (.attack, false): return "\(move) missed! It was \(problem.answer)."
            }
        case .won: return "You beat \(f)! " + winLine
        case .lost: return "\(b) is worn out. Have a rest, then try again!"
        case .catching: return "You throw a Star Jar! Solve it to catch \(f)!"
        case .caught: return "Gotcha! \(f) joined your team!"
        case .slipped: return "Oh! \(f) popped out. It was \(problem.answer). Try one more jar!"
        case .fled: return "\(f) ran off into the grass. It was \(problem.answer). Maybe next time!"
        }
    }

    func begin() { guard phase == .intro else { return }; ask() }

    private func ask() {
        let bossTurn = turn == .dodge && boss
        problem = deal(bossTurn ? (bossTier ?? tier) : tier)
        let moves = turn == .dodge ? foe.moves : buddy.moves
        move = moves[turns / 2 % moves.count]
        phase = .asking
    }

    @discardableResult
    func answer(_ value: Int) -> Bool {
        let right = value == problem.answer
        switch phase {
        case .asking:
            lastDamage = 0
            if turn == .dodge && !right { buddyHP -= 1 }
            if turn == .attack && right { lastDamage = superStrong ? 2 : 1; foeHP = max(0, foeHP - lastDamage) }
            phase = .result(right: right)
        case .catching:
            jarsUsed += 1
            phase = right ? .caught : (jarsUsed >= Battle.jars ? .fled : .slipped)
        default:
            return false
        }
        return right
    }

    func next() {
        guard case .result = phase else { return }
        if foeHP <= 0 { phase = .won; return }
        if buddyHP <= 0 { phase = .lost; return }
        turns += 1
        turn = turn == .dodge ? .attack : .dodge
        ask()
    }

    /// From a won wild battle, or after a beast pops out of the first jar.
    func throwJar() {
        guard catchable, phase == .won || phase == .slipped else { return }
        problem = deal(tier)
        phase = .catching
    }

    func restart() {
        foeHP = foeMax; buddyHP = Battle.hearts; turns = 0; turn = .dodge; lastDamage = 0
        phase = .intro
    }
}
