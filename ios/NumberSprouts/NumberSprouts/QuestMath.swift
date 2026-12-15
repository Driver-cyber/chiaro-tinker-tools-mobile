//  QuestMath.swift — the Math Quest's story, creatures and problems.
//
//  The problems for every battle, by tier: within 10, within 20, to 100 with
//  one small or round number (40 + 7, 56 + 3), times tables (×2, ×5, ×10 and
//  a few ×3 and ×4), and the two boss tiers that save the two-digit work
//  (23 + 14, 4 × 20, 38 + 45) for a boss's own attacks. The quest itself is
//  in Quest.swift.

import Foundation

struct QuestProblem: Equatable {
    let text: String           // "47 + 5"
    let answer: Int
    let options: [Int]         // four, one of them the answer
    let trick: String          // shown after a miss
}

enum QuestTier: CaseIterable {
    case within10, within20, to100, times, bossA, bossB
}

enum QuestMath {
    static func make<G: RandomNumberGenerator>(_ tier: QuestTier, using rng: inout G) -> QuestProblem {
        func r(_ range: ClosedRange<Int>) -> Int { Int.random(in: range, using: &rng) }
        let flip = Bool.random(using: &rng)
        switch tier {
        case .within10:
            if flip {
                let a = r(1...9), b = r(1...(10 - a))
                return add(a, b, using: &rng)
            }
            let a = r(3...10), b = r(1...(a - 1))
            return sub(a, b, using: &rng)
        case .within20:
            if flip {
                let a = r(4...12), b = r(max(2, 11 - a)...min(9, 20 - a))
                return add(a, b, using: &rng)
            }
            let a = r(11...20), b = r(2...9)
            return sub(a, b, using: &rng)
        case .to100:
            switch r(0...3) {
            case 0: return add(r(1...9) * 10, r(1...9), using: &rng)                 // 40 + 7
            case 1: let a = r(12...89); return add(a, r(2...min(9, 99 - a)), using: &rng)   // 56 + 3, 47 + 5
            case 2: let a = r(1...8); return add(a * 10, r(1...(9 - a)) * 10, using: &rng)  // 30 + 50
            default: let a = r(2...9) * 10 + r(3...9); return sub(a, r(1...(a % 10)), using: &rng)  // 48 − 3
            }
        case .times:
            let n = [2, 2, 5, 5, 10, 10, 3, 4][r(0...7)]
            return table(n, r(1...10), using: &rng)
        case .bossA:
            switch r(0...2) {
            case 0:                                                                   // 23 + 14, no carrying
                let t1 = r(1...6), t2 = r(1...(8 - t1)), o1 = r(1...8), o2 = r(0...(9 - o1))
                return add(t1 * 10 + o1, t2 * 10 + o2, using: &rng)
            case 1: let n = r(2...3); return times(n, r(1...(9 / n)) * 10, using: &rng)     // 3 × 20
            default: let a = r(4...9); return sub(a * 10, r(1...(a - 1)) * 10, using: &rng)  // 70 − 30
            }
        case .bossB:
            switch r(0...2) {
            case 0:                                                                   // 38 + 45, with carrying
                let o1 = r(2...9), o2 = r((11 - o1)...9), t1 = r(1...5), t2 = r(1...(8 - t1))
                return add(t1 * 10 + o1, t2 * 10 + o2, using: &rng)
            case 1: let n = r(2...5); return times(n, r(1...(9 / n)) * 10, using: &rng)     // 4 × 20
            default:                                                                  // 68 − 25, no borrowing
                let t1 = r(3...9), o1 = r(2...9), t2 = r(1...(t1 - 1)), o2 = r(1...o1)
                return sub(t1 * 10 + o1, t2 * 10 + o2, using: &rng)
            }
        }
    }

    private static func add<G: RandomNumberGenerator>(_ a: Int, _ b: Int, using rng: inout G) -> QuestProblem {
        let s = a + b
        let trick: String
        if a >= 10 && b >= 10 {
            let tens = a / 10 * 10 + b / 10 * 10, ones = a % 10 + b % 10
            trick = ones == 0 ? "Tens: \(a / 10 * 10) + \(b / 10 * 10) = \(tens)."
                : "Tens: \(a / 10 * 10) + \(b / 10 * 10) = \(tens). Ones: \(a % 10) + \(b % 10) = \(ones). \(tens) + \(ones) = \(s)."
        } else if a % 10 == 0 && a >= 10 {
            trick = "\(a / 10) tens and \(b) ones make \(s)."
        } else if b <= 4 {
            trick = "Start at \(a) and count on \(b): " + (1...b).map { String(a + $0) }.joined(separator: ", ") + "."
        } else if a % 10 + b > 10 && a % 10 != 0 {
            let up = 10 - a % 10
            trick = "\(a) + \(up) = \(a + up), then \(b - up) more is \(s)."
        } else {
            trick = "\(a) + \(b) = \(s)."
        }
        return QuestProblem(text: "\(a) + \(b)", answer: s, options: options(s, using: &rng), trick: trick)
    }

    private static func sub<G: RandomNumberGenerator>(_ a: Int, _ b: Int, using rng: inout G) -> QuestProblem {
        let d = a - b
        let trick: String
        if b >= 10 {
            let tens = a / 10 * 10 - b / 10 * 10, ones = a % 10 - b % 10
            trick = ones == 0 ? "Tens: \(a / 10 * 10) − \(b / 10 * 10) = \(tens)."
                : "Tens: \(a / 10 * 10) − \(b / 10 * 10) = \(tens). Ones: \(a % 10) − \(b % 10) = \(ones). \(tens) + \(ones) = \(d)."
        } else if b <= 4 {
            trick = "Start at \(a) and count back \(b): " + (1...b).map { String(a - $0) }.joined(separator: ", ") + "."
        } else {
            trick = "\(b) + \(d) = \(a), so \(a) − \(b) = \(d)."
        }
        return QuestProblem(text: "\(a) − \(b)", answer: d, options: options(d, using: &rng), trick: trick)
    }

    private static func times<G: RandomNumberGenerator>(_ n: Int, _ tens: Int, using rng: inout G) -> QuestProblem {
        let p = n * tens
        return QuestProblem(text: "\(n) × \(tens)", answer: p, options: options(p, near: [10, 20], using: &rng),
                            trick: "\(n) × \(tens / 10) = \(n * tens / 10), so \(n) × \(tens) = \(p).")
    }

    private static func table<G: RandomNumberGenerator>(_ n: Int, _ k: Int, using rng: inout G) -> QuestProblem {
        let p = n * k
        let trick: String
        if n == 10 { trick = "\(k) tens make \(p)." }
        else if k <= 5 { trick = "Count by \(n)s: " + (1...k).map { String(n * $0) }.joined(separator: ", ") + "." }
        else { trick = "\(n) × 5 = \(n * 5), then \(k - 5) more \(n)s: \(n * 5) + \(n * (k - 5)) = \(p)." }
        return QuestProblem(text: "\(n) × \(k)", answer: p, options: options(p, near: [n, 1, 2], using: &rng), trick: trick)
    }

    /// The answer and three near misses: one off, two off, ten off.
    static func options<G: RandomNumberGenerator>(_ answer: Int, near: [Int] = [1, 2, 10], using rng: inout G) -> [Int] {
        var pool = near.flatMap { [answer + $0, answer - $0] }.filter { $0 >= 0 && $0 != answer }
        pool.shuffle(using: &rng)
        var out = [answer]
        for v in pool where out.count < 4 && !out.contains(v) { out.append(v) }
        var extra = answer + 3
        while out.count < 4 { if !out.contains(extra) { out.append(extra) }; extra += 1 }
        return out.shuffled(using: &rng)
    }
}

