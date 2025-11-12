import Foundation

public struct HandEvaluator {
    public static func evaluateSeven(_ cards: [Card]) -> HandRank {
        let sorted = cards.sorted { $0.rank.rawValue > $1.rank.rawValue }
        let rankCounts = Dictionary(grouping: sorted, by: { $0.rank.rawValue }).mapValues { $0.count }
        let suitGroups = Dictionary(grouping: sorted, by: { $0.suit })
        let uniqueRanksDesc = Array(Set(sorted.map { $0.rank.rawValue })).sorted(by: >)

        if let sf = straightFlush(sorted) { return sf }
        if let fk = fourOfKind(rankCounts) { return fk }
        if let fh = fullHouse(rankCounts) { return fh }
        if let fl = flush(suitGroups) { return fl }
        if let st = straight(uniqueRanksDesc) { return st }
        if let tk = threeOfKind(rankCounts, kickers: uniqueRanksDesc) { return tk }
        if let tp = twoPair(rankCounts, kickers: uniqueRanksDesc) { return tp }
        if let pr = pair(rankCounts, kickers: uniqueRanksDesc) { return pr }
        return HandRank(category: .highCard, ranks: Array(uniqueRanksDesc.prefix(5)))
    }

    private static func straightFlush(_ cards: [Card]) -> HandRank? {
        let suits = Dictionary(grouping: cards, by: { $0.suit })
        for (_, group) in suits {
            if group.count >= 5 {
                let ur = Array(Set(group.map { $0.rank.rawValue })).sorted(by: >)
                if let high = straightHigh(from: ur) {
                    return HandRank(category: .straightFlush, ranks: [high])
                }
            }
        }
        return nil
    }

    private static func fourOfKind(_ rankCounts: [Int: Int]) -> HandRank? {
        let quads = rankCounts.filter { $0.value == 4 }.keys.sorted(by: >)
        if let q = quads.first {
            let kickers = rankCounts.keys.filter { $0 != q }.sorted(by: >)
            return HandRank(category: .fourOfKind, ranks: [q, kickers.first ?? 0])
        }
        return nil
    }

    private static func fullHouse(_ rankCounts: [Int: Int]) -> HandRank? {
        let trips = rankCounts.filter { $0.value >= 3 }.keys.sorted(by: >)
        let pairs = rankCounts.filter { $0.value >= 2 }.keys.sorted(by: >)
        if let t = trips.first {
            let pairCandidates = pairs.filter { $0 != t }
            if let p = pairCandidates.first {
                return HandRank(category: .fullHouse, ranks: [t, p])
            }
            if trips.count >= 2 {
                return HandRank(category: .fullHouse, ranks: [trips[0], trips[1]])
            }
        }
        return nil
    }

    private static func flush(_ suitGroups: [Suit: [Card]]) -> HandRank? {
        for (_, group) in suitGroups {
            if group.count >= 5 {
                let ranks = group.map { $0.rank.rawValue }.sorted(by: >)
                return HandRank(category: .flush, ranks: Array(ranks.prefix(5)))
            }
        }
        return nil
    }

    private static func straight(_ uniqueRanksDesc: [Int]) -> HandRank? {
        if let high = straightHigh(from: uniqueRanksDesc) {
            return HandRank(category: .straight, ranks: [high])
        }
        return nil
    }

    private static func threeOfKind(_ rankCounts: [Int: Int], kickers: [Int]) -> HandRank? {
        let trips = rankCounts.filter { $0.value == 3 }.keys.sorted(by: >)
        if let t = trips.first {
            let ks = kickers.filter { $0 != t }
            return HandRank(category: .threeOfKind, ranks: [t] + Array(ks.prefix(2)))
        }
        return nil
    }

    private static func twoPair(_ rankCounts: [Int: Int], kickers: [Int]) -> HandRank? {
        let pairs = rankCounts.filter { $0.value == 2 }.keys.sorted(by: >)
        if pairs.count >= 2 {
            let p1 = pairs[0]
            let p2 = pairs[1]
            let ks = kickers.filter { $0 != p1 && $0 != p2 }
            return HandRank(category: .twoPair, ranks: [p1, p2, ks.first ?? 0])
        }
        return nil
    }

    private static func pair(_ rankCounts: [Int: Int], kickers: [Int]) -> HandRank? {
        let pairs = rankCounts.filter { $0.value == 2 }.keys.sorted(by: >)
        if let p = pairs.first {
            let ks = kickers.filter { $0 != p }
            return HandRank(category: .pair, ranks: [p] + Array(ks.prefix(3)))
        }
        return nil
    }

    private static func straightHigh(from ranksDesc: [Int]) -> Int? {
        var r = ranksDesc
        if r.contains(14) { r.append(1) }
        let s = Set(r)
        var current = 0
        var last = Int.max
        var bestHigh: Int?
        for v in r.sorted(by: >) {
            if last == v + 1 {
                current += 1
            } else {
                current = 1
            }
            last = v
            if current >= 5 {
                if v == 1 { bestHigh = 5 } else { bestHigh = v + 4 }
            }
        }
        if bestHigh == nil {
            let vals = Array(s).sorted()
            if vals.count >= 5 {
                for i in 0..<(vals.count - 4) {
                    let window = Array(vals[i..<(i+5)])
                    if window[0]+4 == window[4] && Set(window).count == 5 {
                        bestHigh = window[4]
                    }
                }
            }
        }
        return bestHigh
    }
}
