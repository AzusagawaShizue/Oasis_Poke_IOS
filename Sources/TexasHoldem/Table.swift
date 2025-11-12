import Foundation

public struct Table {
    public var players: [Player]
    public var dealerIndex: Int
    public var smallBlind: Int
    public var bigBlind: Int
    public var deck: Deck
    public var community: [Card]
    public var street: Street

    public init(players: [Player], dealerIndex: Int, smallBlind: Int, bigBlind: Int, shuffled: Bool = true) {
        self.players = players
        self.dealerIndex = dealerIndex
        self.smallBlind = smallBlind
        self.bigBlind = bigBlind
        self.deck = Deck(shuffled: shuffled)
        self.community = []
        self.street = .preflop
    }

    public mutating func dealHole() {
        for i in 0..<players.count {
            if let c1 = deck.draw(), let c2 = deck.draw() {
                players[i].hole = [c1, c2]
            }
        }
    }

    public mutating func dealFlopTurnRiver() {
        if street == .preflop {
            community.append(deck.draw()!)
            community.append(deck.draw()!)
            community.append(deck.draw()!)
            street = .flop
        }
        if street == .flop {
            community.append(deck.draw()!)
            street = .turn
        }
        if street == .turn {
            community.append(deck.draw()!)
            street = .river
        }
    }

    public func showdownPayouts() -> [Payout] {
        var contrib: [String: Int] = [:]
        var folded = Set<String>()
        var allIns: [String: Int] = [:]
        for p in players {
            contrib[p.id] = p.committed
            if p.folded { folded.insert(p.id) }
            if p.allIn { allIns[p.id] = p.committed }
        }
        let pots = PotManager.computePots(contributions: contrib, folded: folded, allInCaps: allIns)
        var ranks: [String: HandRank] = [:]
        for p in players where !p.folded {
            let seven = p.hole + community
            ranks[p.id] = HandEvaluator.evaluateSeven(seven)
        }
        var payouts: [Payout] = []
        for pot in pots {
            let elig = players.filter { pot.eligible.contains($0.id) && !$0.folded }
            if elig.isEmpty { continue }
            let best = elig.max { a, b in
                guard let ra = ranks[a.id], let rb = ranks[b.id] else { return false }
                return ra < rb
            }
            if let w = best { payouts.append(Payout(id: w.id, amount: pot.amount)) }
        }
        return payouts
    }
}
