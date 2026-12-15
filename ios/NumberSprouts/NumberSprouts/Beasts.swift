//  Beasts.swift — every beast in Number Sprouts, all original.
//
//  A beast belongs to a line (Cinder → Flarefox → Solarvix) and has an element.
//  Each element is strong against one or two others, which doubles a hit.
//  Pure data and SwiftUI colours, no UIKit, so tools/beast-sheet.swift can
//  draw them all on the Mac.

import SwiftUI

enum Element: String, CaseIterable, Codable {
    case fire, water, leaf, spark, stone, sky, frost, moon

    var name: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .fire: return Color(rgb: 0xEF6A2E)
        case .water: return Color(rgb: 0x2F8FD6)
        case .leaf: return Color(rgb: 0x3E9E4A)
        case .spark: return Color(rgb: 0xE0A800)
        case .stone: return Color(rgb: 0x8C7F6E)
        case .sky: return Color(rgb: 0x5CA8E6)
        case .frost: return Color(rgb: 0x49B5D1)
        case .moon: return Color(rgb: 0x7B5CC9)
        }
    }

    var symbol: String {
        switch self {
        case .fire: return "flame.fill"
        case .water: return "drop.fill"
        case .leaf: return "leaf.fill"
        case .spark: return "bolt.fill"
        case .stone: return "mountain.2.fill"
        case .sky: return "wind"
        case .frost: return "snowflake"
        case .moon: return "moon.stars.fill"
        }
    }

    /// What flies across the arena when a beast of this element attacks.
    var blast: String {
        switch self {
        case .fire: return "🔥"
        case .water: return "💧"
        case .leaf: return "🍃"
        case .spark: return "⚡️"
        case .stone: return "🪨"
        case .sky: return "🌀"
        case .frost: return "❄️"
        case .moon: return "✨"
        }
    }

    var strongAgainst: [Element] {
        switch self {
        case .fire: return [.leaf, .frost]
        case .water: return [.fire, .stone]
        case .leaf: return [.water, .stone]
        case .spark: return [.water, .sky]
        case .stone: return [.fire, .spark]
        case .sky: return [.leaf]
        case .frost: return [.sky, .leaf]
        case .moon: return [.moon, .spark]
        }
    }

    func beats(_ other: Element) -> Bool { strongAgainst.contains(other) }
}

struct Species: Identifiable {
    let id: String
    let name: String
    let line: String
    let stage: Int             // 1, 2, 3
    let element: Element
    let kind: String           // "fire fox kit"
    let moves: [String]
    let look: BeastLook
}

enum Beasts {
    /// Book order: the three buddies first, then by where you meet them.
    static let all: [Species] = [
        // Buddies
        Species(id: "cinder", name: "Cinder", line: "cinder", stage: 1, element: .fire, kind: "fire fox kit", moves: ["Spark Pounce", "Flame Twirl"],
                look: BeastLook(body: .round, ears: .pointy, tail: .flame, skin: 0xF2884B, belly: 0xFFE3C2, accent: 0xFF6A3D, size: 0.78)),
        Species(id: "flarefox", name: "Flarefox", line: "cinder", stage: 2, element: .fire, kind: "fire fox", moves: ["Flame Twirl", "Blaze Dash"],
                look: BeastLook(body: .tall, ears: .pointy, tail: .flame, top: .flame, skin: 0xE8663A, belly: 0xFFE3C2, accent: 0xFF5A2E, size: 0.9)),
        Species(id: "solarvix", name: "Solarvix", line: "cinder", stage: 3, element: .fire, kind: "sun fox", moves: ["Blaze Dash", "Sunburst"],
                look: BeastLook(body: .tall, ears: .pointy, tail: .flame, back: .spikes, top: .flame, eyes: .fierce, skin: 0xD9482B, belly: 0xFFE8C8, accent: 0xFFB02E)),

        Species(id: "puddles", name: "Puddles", line: "puddles", stage: 1, element: .water, kind: "puddle newt", moves: ["Bubble Pop", "Wave Roll"],
                look: BeastLook(body: .round, ears: .fins, tail: .fin, skin: 0x7FD3E8, belly: 0xE8F9FF, accent: 0xFF9DBB, size: 0.78)),
        Species(id: "ripplet", name: "Ripplet", line: "puddles", stage: 2, element: .water, kind: "river newt", moves: ["Wave Roll", "Splash Slam"],
                look: BeastLook(body: .tall, ears: .fins, tail: .fin, top: .tuft, skin: 0x4CB8DE, belly: 0xE3F6FF, accent: 0xF77FAA, size: 0.9)),
        Species(id: "tidecrest", name: "Tidecrest", line: "puddles", stage: 3, element: .water, kind: "tide dragon", moves: ["Splash Slam", "Tidal Crash"],
                look: BeastLook(body: .long, ears: .fins, tail: .fin, back: .bigWings, top: .gem, eyes: .fierce, skin: 0x2B93C9, belly: 0xDDF2FF, accent: 0x7FD3F0, snout: true)),

        Species(id: "sprig", name: "Sprig", line: "sprig", stage: 1, element: .leaf, kind: "leaf lizard", moves: ["Leaf Swirl", "Thorn Dash"],
                look: BeastLook(body: .long, tail: .leaf, top: .sprout, skin: 0x86D163, belly: 0xEFF9DF, accent: 0x3E9A3A, size: 0.78, snout: true)),
        Species(id: "vinescale", name: "Vinescale", line: "sprig", stage: 2, element: .leaf, kind: "vine lizard", moves: ["Thorn Dash", "Vine Whip"],
                look: BeastLook(body: .long, ears: .leaves, tail: .leaf, top: .sprout, skin: 0x5DB84B, belly: 0xE6F5D3, accent: 0x2F8A2D, size: 0.9, snout: true)),
        Species(id: "grovedrake", name: "Grovedrake", line: "sprig", stage: 3, element: .leaf, kind: "forest dragon", moves: ["Vine Whip", "Forest Roar"],
                look: BeastLook(body: .long, ears: .horns, tail: .leaf, back: .bigWings, top: .sprout, eyes: .fierce, skin: 0x3E9A46, belly: 0xE2F2CF, accent: 0x7BD15A, snout: true)),

        // Sprout Hollow
        Species(id: "boghop", name: "Bog Hopper", line: "boghop", stage: 1, element: .water, kind: "puddle frog", moves: ["Mud Splash", "Big Hop"],
                look: BeastLook(body: .blob, skin: 0x7CC77F, belly: 0xF0F7D4, accent: 0x3E8E41, size: 0.8)),
        Species(id: "bogbaron", name: "Bog Baron", line: "boghop", stage: 2, element: .water, kind: "pond king frog", moves: ["Big Hop", "Swamp Wave"],
                look: BeastLook(body: .blob, top: .crown, eyes: .sleepy, skin: 0x58AE62, belly: 0xEEF5CF, accent: 0x2E7A35)),
        Species(id: "hootle", name: "Hootle", line: "hootle", stage: 1, element: .sky, kind: "twig owl", moves: ["Wing Flap", "Twig Toss"],
                look: BeastLook(body: .bird, ears: .tufts, back: .wings, skin: 0xB0835C, belly: 0xF4E3C8, accent: 0x7A5233, size: 0.8)),
        Species(id: "hootwise", name: "Hootwise", line: "hootle", stage: 2, element: .sky, kind: "wise owl", moves: ["Twig Toss", "Gale Hoot"],
                look: BeastLook(body: .bird, ears: .tufts, back: .bigWings, top: .star, eyes: .sleepy, skin: 0x8A6142, belly: 0xF1DDBF, accent: 0x5B3B24)),
        Species(id: "zappip", name: "Zappip", line: "zappip", stage: 1, element: .spark, kind: "spark hedgehog", moves: ["Zap", "Static Roll"],
                look: BeastLook(body: .round, ears: .round, tail: .bolt, back: .spikes, skin: 0xFFD447, belly: 0xFFF4C7, accent: 0xF0A500, size: 0.75)),
        Species(id: "voltquill", name: "Voltquill", line: "zappip", stage: 2, element: .spark, kind: "thunder hedgehog", moves: ["Static Roll", "Thunder Quill"],
                look: BeastLook(body: .tall, ears: .pointy, tail: .bolt, back: .spikes, top: .tuft, eyes: .fierce, skin: 0xF5C518, belly: 0xFFF1BA, accent: 0xD98C00)),
        Species(id: "pebbit", name: "Pebbit", line: "pebbit", stage: 1, element: .stone, kind: "pebble bunny", moves: ["Pebble Toss", "Hop Kick"],
                look: BeastLook(body: .round, ears: .bunny, tail: .puff, skin: 0xC4BEB3, belly: 0xF2EFE8, accent: 0xE9B7BE, size: 0.75)),
        Species(id: "boulderbun", name: "Boulderbun", line: "pebbit", stage: 2, element: .stone, kind: "boulder bunny", moves: ["Hop Kick", "Rockslide"],
                look: BeastLook(body: .tall, ears: .bunny, tail: .puff, back: .crystals, skin: 0xA39C8B, belly: 0xE9E4D8, accent: 0x7E7768)),
        Species(id: "fluffin", name: "Fluffin", line: "fluffin", stage: 1, element: .sky, kind: "cloud puff", moves: ["Puff", "Breeze"],
                look: BeastLook(body: .blob, back: .wings, top: .tuft, skin: 0xEEF6FF, belly: 0xFFFFFF, accent: 0x9CC9F5, size: 0.7)),
        Species(id: "stormpuff", name: "Stormpuff", line: "fluffin", stage: 2, element: .sky, kind: "thundercloud", moves: ["Breeze", "Storm Cloud"],
                look: BeastLook(body: .blob, tail: .bolt, back: .bigWings, top: .tuft, eyes: .fierce, skin: 0xB7C4D8, belly: 0xE8EEF7, accent: 0x5F7393)),
        Species(id: "mossnail", name: "Mossnail", line: "mossnail", stage: 1, element: .leaf, kind: "moss snail", moves: ["Slime Slide", "Moss Toss"],
                look: BeastLook(body: .blob, ears: .antennae, back: .shell, skin: 0xD6EBA0, belly: 0xF6FBE4, accent: 0x7FAE4A, size: 0.8)),
        Species(id: "echo", name: "Echo", line: "echo", stage: 1, element: .moon, kind: "cave bat", moves: ["Squeak Wave", "Swoop"],
                look: BeastLook(body: .round, ears: .pointy, back: .wings, skin: 0x8A71C4, belly: 0xDCD0F7, accent: 0x5A4396, size: 0.8)),
        Species(id: "echowing", name: "Echowing", line: "echo", stage: 2, element: .moon, kind: "night bat", moves: ["Swoop", "Night Shriek"],
                look: BeastLook(body: .tall, ears: .pointy, back: .bigWings, eyes: .fierce, skin: 0x5E489E, belly: 0xCFC0F0, accent: 0x3D2C78)),
        Species(id: "rocky", name: "Rocky", line: "rocky", stage: 1, element: .stone, kind: "mountain goat", moves: ["Head Bonk", "Rock Roll"],
                look: BeastLook(body: .tall, ears: .horns, skin: 0xD3CDC2, belly: 0xF4F1EA, accent: 0x8C8577, size: 0.85, snout: true)),
        Species(id: "rockram", name: "Rockram", line: "rocky", stage: 2, element: .stone, kind: "cliff ram", moves: ["Rock Roll", "Boulder Bash"],
                look: BeastLook(body: .tall, ears: .horns, back: .crystals, eyes: .fierce, skin: 0xA59E91, belly: 0xEDE8DD, accent: 0x6D8FB0, snout: true)),
        Species(id: "grumble", name: "Grumble", line: "grumble", stage: 1, element: .stone, kind: "boulder bear", moves: ["Bear Hug", "Big Stomp"],
                look: BeastLook(body: .round, ears: .round, back: .crystals, eyes: .fierce, skin: 0x9C6B4E, belly: 0xE8CFAF, accent: 0xA7A9B4, snout: true)),
        Species(id: "smokewing", name: "Smokewing", line: "smokewing", stage: 1, element: .fire, kind: "sleepy dragon", moves: ["Fire Puff", "Tail Swish", "Smoke Ring"],
                look: BeastLook(body: .long, ears: .horns, tail: .flame, back: .bigWings, eyes: .sleepy, skin: 0x8C7AA0, belly: 0xF0D9C0, accent: 0xFF7A3D, snout: true)),

        // Frostmere
        Species(id: "snowpip", name: "Snowpip", line: "snowpip", stage: 1, element: .frost, kind: "snow seal pup", moves: ["Snow Toss", "Ice Slide"],
                look: BeastLook(body: .blob, tail: .fin, skin: 0xF4F8FB, belly: 0xFFFFFF, accent: 0x9ED3F0, size: 0.75)),
        Species(id: "glacipup", name: "Glacipup", line: "snowpip", stage: 2, element: .frost, kind: "glacier seal", moves: ["Ice Slide", "Blizzard"],
                look: BeastLook(body: .blob, ears: .fins, tail: .fin, top: .gem, skin: 0xD5ECF8, belly: 0xF7FCFF, accent: 0x5BB6E8)),
        Species(id: "bubbloo", name: "Bubbloo", line: "bubbloo", stage: 1, element: .water, kind: "bubble jelly", moves: ["Bubble", "Jelly Wobble"],
                look: BeastLook(body: .ghost, ears: .antennae, skin: 0xA6DEF3, belly: 0xDAF4FD, accent: 0x4FB3D9, size: 0.75)),
        Species(id: "jellumin", name: "Jellumin", line: "bubbloo", stage: 2, element: .water, kind: "glow jelly", moves: ["Jelly Wobble", "Glow Wave"],
                look: BeastLook(body: .ghost, ears: .antennae, top: .gem, skin: 0x7FCBE8, belly: 0xCFEFFB, accent: 0xFF8FC8)),
        Species(id: "glimmer", name: "Glimmer", line: "glimmer", stage: 1, element: .moon, kind: "moon sprite", moves: ["Twinkle", "Spooky Boo"],
                look: BeastLook(body: .ghost, top: .star, skin: 0xD0C1F5, belly: 0xF0EAFF, accent: 0x8E73D9, size: 0.75)),
        Species(id: "duskwisp", name: "Duskwisp", line: "glimmer", stage: 2, element: .moon, kind: "dusk sprite", moves: ["Spooky Boo", "Moonbeam"],
                look: BeastLook(body: .ghost, ears: .tufts, top: .star, eyes: .fierce, skin: 0x8F79D6, belly: 0xDCD2FA, accent: 0x5A43A8)),
        Species(id: "shiverwing", name: "Shiverwing", line: "shiverwing", stage: 1, element: .frost, kind: "frost moth", moves: ["Frost Flutter", "Snow Dust"],
                look: BeastLook(body: .round, ears: .antennae, back: .bigWings, skin: 0xE4F2FA, belly: 0xFFFFFF, accent: 0x9FD4F0, size: 0.85)),
        Species(id: "brrumble", name: "Brrumble", line: "brrumble", stage: 1, element: .frost, kind: "snow yeti", moves: ["Snow Stomp", "Yeti Yell"],
                look: BeastLook(body: .round, ears: .round, back: .spikes, eyes: .fierce, skin: 0xF4F7FA, belly: 0xD7E8F4, accent: 0x8FC3E6, snout: true)),
        Species(id: "glacia", name: "Glacia", line: "glacia", stage: 1, element: .frost, kind: "ice dragon queen", moves: ["Ice Breath", "Snow Storm", "Frost Crown"],
                look: BeastLook(body: .long, ears: .horns, tail: .spike, back: .bigWings, top: .crown, eyes: .sleepy, skin: 0xA4D9F2, belly: 0xEFFAFF, accent: 0x4BA3D6, snout: true)),

        // Thunder Isles
        Species(id: "cragcrab", name: "Cragcrab", line: "cragcrab", stage: 1, element: .stone, kind: "rock crab", moves: ["Pinch", "Shell Bash"],
                look: BeastLook(body: .round, ears: .antennae, back: .shell, skin: 0xE8876B, belly: 0xFBE3D9, accent: 0x9E6B4A, size: 0.85)),
        Species(id: "sparkfly", name: "Sparkfly", line: "sparkfly", stage: 1, element: .spark, kind: "glow bug", moves: ["Glow", "Zap Zip"],
                look: BeastLook(body: .round, ears: .antennae, tail: .puff, back: .wings, skin: 0x5F7196, belly: 0xFFF4B0, accent: 0xFFE14D, size: 0.7)),
        Species(id: "lumifly", name: "Lumifly", line: "sparkfly", stage: 2, element: .spark, kind: "lantern bug", moves: ["Zap Zip", "Light Show"],
                look: BeastLook(body: .tall, ears: .antennae, tail: .puff, back: .bigWings, top: .star, skin: 0x4B5D85, belly: 0xFFF1A0, accent: 0xFFD92E)),
        Species(id: "thunderhoof", name: "Thunderhoof", line: "thunderhoof", stage: 1, element: .spark, kind: "storm stag", moves: ["Thunder Stomp", "Bolt Charge"],
                look: BeastLook(body: .tall, ears: .horns, tail: .bolt, back: .spikes, top: .tuft, eyes: .fierce, skin: 0x47557A, belly: 0xC9D3EA, accent: 0xFFD447, snout: true)),
        Species(id: "nimbusk", name: "Nimbusk", line: "nimbusk", stage: 1, element: .sky, kind: "sky serpent", moves: ["Cloud Crash", "Wind Wall", "Storm Crown"],
                look: BeastLook(body: .long, ears: .fins, tail: .curl, back: .bigWings, top: .crown, eyes: .fierce, skin: 0x6FA8DC, belly: 0xEAF3FC, accent: 0xB8DAF7, snout: true)),
    ]

    private static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
    static func species(_ id: String) -> Species? { byID[id] }

    static func line(_ line: String) -> [Species] { all.filter { $0.line == line }.sorted { $0.stage < $1.stage } }

    static let starters = ["cinder", "puddles", "sprig"]

    /// The level each next stage arrives at: the buddies grow twice, the rest once.
    static func evolveLevels(_ line: String) -> [Int] { starters.contains(line) ? [5, 12] : [7] }

    /// The beast a line has become at a level.
    static func form(_ line: String, level: Int) -> Species {
        let stages = self.line(line)
        let reached = evolveLevels(line).filter { level >= $0 }.count
        return stages[min(reached, stages.count - 1)]
    }

    /// Experience to level: two points a level, starting at 1.
    static func level(xp: Int) -> Int { 1 + xp / 2 }
}
