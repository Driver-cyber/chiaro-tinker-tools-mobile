//  Profiles.swift — who's playing, and what each kid has earned.
//
//  One profile per kid. Each keeps its own stars (per mode) and finished
//  pictures, so the kids' progress never mixes. Everything lives in
//  UserDefaults on this phone as one small JSON blob; nothing is sent anywhere.

import Foundation
import SwiftUI

struct Profile: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var icon: String              // an emoji, or an SF Symbol name when `isSymbol`
    var isSymbol = false
    var color: Int = 0            // index into Theme.tileColors
    var stars: [String: Int] = [:]          // mode id → stars earned, all rounds
    var rounds: [String: Int] = [:]         // mode id → rounds finished
    var pictures: Set<String> = []          // finished Draw pictures, "dr.steps/boat"
    var lastMode: String?
    var quest = QuestSave()

    init(id: UUID = UUID(), name: String, icon: String, isSymbol: Bool = false, color: Int = 0) {
        self.id = id; self.name = name; self.icon = icon; self.isSymbol = isSymbol; self.color = color
    }

    /// Tolerant decoding: a field added later is simply empty in older saves.
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        icon = try c.decode(String.self, forKey: .icon)
        isSymbol = try c.decodeIfPresent(Bool.self, forKey: .isSymbol) ?? false
        color = try c.decodeIfPresent(Int.self, forKey: .color) ?? 0
        stars = try c.decodeIfPresent([String: Int].self, forKey: .stars) ?? [:]
        rounds = try c.decodeIfPresent([String: Int].self, forKey: .rounds) ?? [:]
        pictures = try c.decodeIfPresent(Set<String>.self, forKey: .pictures) ?? []
        lastMode = try c.decodeIfPresent(String.self, forKey: .lastMode)
        quest = try c.decodeIfPresent(QuestSave.self, forKey: .quest) ?? QuestSave()
    }
}

final class AppModel: ObservableObject {
    /// Home is a menu: Math Quest first, then Paint by Number, Make It True, Dot to Dot and the card games, each one level down.
    enum Screen: Equatable { case who, home, paint, games, dots, quest, makeTrue, play(String, picture: String? = nil) }

    @Published private(set) var profiles: [Profile] = []
    @Published var currentID: UUID?
    @Published var screen: Screen = .who
    /// Where a game's Back or Done returns to: the screen it was started from.
    private(set) var back: Screen = .home

    static let storeKey = "ns.profiles.v1"
    private let store: UserDefaults

    init(store: UserDefaults = .standard) {
        self.store = store
        load()
        #if DEBUG
        demo()
        #endif
    }

    #if DEBUG
    /// Screenshots on the simulator: NS_SHOT=home|paint|quest starts on that
    /// screen as a demo player partway through the quest. Debug builds only.
    private func demo() {
        guard let shot = ProcessInfo.processInfo.environment["NS_SHOT"] else { return }
        var p = Profile(name: "Sam", icon: "🦊")
        p.quest = QuestSave(buddy: "cinder", cleared: 7)
        for id in ["cinder", "boghop", "hootle", "grumble", "echo", "rocky", "smokewing", "snowpip", "pebbit", "zappip"] { p.quest.add(id) }
        p.quest.team["cinder"] = 10
        p.quest.seen.formUnion(["flarefox", "fluffin", "bubbloo"])
        profiles = [p]; currentID = p.id
        screen = shot == "paint" ? .paint : shot == "quest" ? .quest : shot == "maketrue" ? .makeTrue : .home
    }
    #endif

    var current: Profile? { profiles.first { $0.id == currentID } }

    func choose(_ p: Profile) {
        currentID = p.id
        screen = .home
        back = .home
        Haptics.tick()
    }

    func switchPlayer() { screen = .who }

    func play(_ modeID: String, picture: String? = nil) {
        update { $0.lastMode = modeID }
        if case .play = screen {} else { back = screen }
        screen = .play(modeID, picture: picture)
    }

    func goBack() { screen = back }

    /// Adds or replaces a profile by id.
    func save(_ p: Profile) {
        let name = p.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        var p = p
        p.name = name
        if let i = profiles.firstIndex(where: { $0.id == p.id }) { profiles[i] = p } else { profiles.append(p) }
        persist()
    }

    func recordRound(mode: String, stars: Int) {
        update {
            $0.stars[mode, default: 0] += stars
            $0.rounds[mode, default: 0] += 1
        }
    }

    /// Make It True gives a star for each new way, one at a time.
    func addStars(mode: String, _ n: Int) {
        update { $0.stars[mode, default: 0] += n }
    }

    func saveQuest(_ change: (inout QuestSave) -> Void) {
        update { change(&$0.quest) }
    }

    func recordPicture(_ key: String) {
        update { $0.pictures.insert(key) }
    }

    private func update(_ change: (inout Profile) -> Void) {
        guard let id = currentID, let i = profiles.firstIndex(where: { $0.id == id }) else { return }
        change(&profiles[i])
        persist()
    }

    private func load() {
        guard let data = store.data(forKey: Self.storeKey),
              let saved = try? JSONDecoder().decode([Profile].self, from: data) else { return }
        profiles = saved
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(profiles) { store.set(data, forKey: Self.storeKey) }
    }
}
