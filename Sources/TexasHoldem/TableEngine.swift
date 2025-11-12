import Foundation

public final class TableEngine {
    public private(set) var table: Table
    public private(set) var state: GameState = .idle
    public private(set) var toActIndex: Int = 0
    public private(set) var rules: BettingRules
    private var actionsInRound: Int = 0

    public init(players: [Player], dealerIndex: Int, smallBlind: Int, bigBlind: Int, rules: BettingRules) {
        self.table = Table(players: players, dealerIndex: dealerIndex, smallBlind: smallBlind, bigBlind: bigBlind, shuffled: true)
        self.rules = rules
    }

    public func startHand() {
        table.community = []
        for i in 0..<table.players.count {
            table.players[i].hole = []
            table.players[i].folded = false
            table.players[i].allIn = false
            table.players[i].committed = 0
            table.players[i].roundCommitted = 0
        }
        if table.deck.count == 0 {
            table.deck = Deck(shuffled: true)
        }
        state = .preflopDeal
        dealHole()
        postBlinds()
        state = .preflopBet
        toActIndex = (table.dealerIndex + 3) % table.players.count
        actionsInRound = 0
    }

    private func dealHole() {
        for i in 0..<table.players.count {
            if let c1 = table.deck.draw(), let c2 = table.deck.draw() {
                table.players[i].hole = [c1, c2]
            }
        }
    }

    private func postBlinds() {
        let sb = (table.dealerIndex + 1) % table.players.count
        let bb = (table.dealerIndex + 2) % table.players.count
        charge(index: sb, amount: table.smallBlind)
        charge(index: bb, amount: table.bigBlind)
        table.players[sb].roundCommitted = table.smallBlind
        table.players[bb].roundCommitted = table.bigBlind
    }

    private func burn() {
        _ = table.deck.draw()
    }

    public func advanceStreetIfRoundClosed() {
        if roundClosed() {
            let actives = table.players.filter { !$0.folded && !$0.allIn }
            if actives.count <= 1 {
                for i in 0..<table.players.count { table.players[i].roundCommitted = 0 }
                state = .showdown
                table.street = .showdown
                return
            }
            for i in 0..<table.players.count { table.players[i].roundCommitted = 0 }
            actionsInRound = 0
            switch table.street {
            case .preflop:
                state = .flopDeal
                burn()
                if let a = table.deck.draw(), let b = table.deck.draw(), let c = table.deck.draw() {
                    table.community.append(contentsOf: [a,b,c])
                }
                table.street = .flop
                state = .flopBet
            case .flop:
                state = .turnDeal
                burn()
                if let a = table.deck.draw() { table.community.append(a) }
                table.street = .turn
                state = .turnBet
            case .turn:
                state = .riverDeal
                burn()
                if let a = table.deck.draw() { table.community.append(a) }
                table.street = .river
                state = .riverBet
            case .river:
                state = .showdown
            default:
                break
            }
            toActIndex = nextToActFrom(dealerAfter: table.dealerIndex)
        }
    }

    private func nextToActFrom(dealerAfter idx: Int) -> Int {
        let start = (idx + 1) % table.players.count
        var i = start
        while true {
            let p = table.players[i]
            if !p.folded && !p.allIn { return i }
            i = (i + 1) % table.players.count
        }
    }

    private func roundClosed() -> Bool {
        let actives = table.players.filter { !$0.folded && !$0.allIn }
        if actives.count <= 1 { return true }
        let maxRC = table.players.map { $0.roundCommitted }.max() ?? 0
        for p in actives { if p.roundCommitted != maxRC { return false } }
        return actionsInRound >= actives.count
    }

    public func applyAction(playerIndex: Int, type: ActionType) -> ActionResult {
        if playerIndex != toActIndex { return ActionResult(applied: false, error: "not_turn") }
        var p = table.players[playerIndex]
        if p.folded || p.allIn { return ActionResult(applied: false, error: "invalid_state") }
        switch type {
        case .fold:
            p.folded = true
            table.players[playerIndex] = p
            toActIndex = nextActorAfter(playerIndex)
            actionsInRound += 1
            return ActionResult(applied: true, error: nil)
        case .check:
            let maxRC = table.players.map { $0.roundCommitted }.max() ?? 0
            if p.roundCommitted == maxRC {
                toActIndex = nextActorAfter(playerIndex)
                actionsInRound += 1
                return ActionResult(applied: true, error: nil)
            } else {
                return ActionResult(applied: false, error: "cannot_check")
            }
        case .call:
            let maxRC = table.players.map { $0.roundCommitted }.max() ?? 0
            let need = max(0, maxRC - p.roundCommitted)
            charge(index: playerIndex, amount: need)
            table.players[playerIndex].roundCommitted += need
            toActIndex = nextActorAfter(playerIndex)
            actionsInRound += 1
            return ActionResult(applied: true, error: nil)
        case .bet(let amt):
            let maxRC = table.players.map { $0.roundCommitted }.max() ?? 0
            if maxRC > 0 { return ActionResult(applied: false, error: "cannot_bet_after_raise") }
            if amt < rules.bigBlind { return ActionResult(applied: false, error: "bet_too_small") }
            charge(index: playerIndex, amount: amt)
            table.players[playerIndex].roundCommitted += amt
            toActIndex = nextActorAfter(playerIndex)
            actionsInRound += 1
            return ActionResult(applied: true, error: nil)
        case .raise(let toAmt):
            let maxRC = table.players.map { $0.roundCommitted }.max() ?? 0
            let diff = toAmt - maxRC
            if diff < rules.minRaise { return ActionResult(applied: false, error: "raise_too_small") }
            let need = max(0, toAmt - p.roundCommitted)
            charge(index: playerIndex, amount: need)
            table.players[playerIndex].roundCommitted += need
            toActIndex = nextActorAfter(playerIndex)
            actionsInRound += 1
            return ActionResult(applied: true, error: nil)
        }
    }

    private func nextActorAfter(_ idx: Int) -> Int {
        var i = (idx + 1) % table.players.count
        while true {
            let p = table.players[i]
            if !p.folded && !p.allIn { return i }
            i = (i + 1) % table.players.count
        }
    }

    private func charge(index: Int, amount: Int) {
        var p = table.players[index]
        let pay = min(amount, p.stack)
        p.stack -= pay
        p.committed += pay
        if p.stack == 0 { p.allIn = true }
        table.players[index] = p
    }

    public func payouts() -> [Payout] {
        return table.showdownPayouts()
    }

    public func useDeck(cards: [Card]) {
        // Ensure given cards are drawn in provided order: first element to be drawn first.
        // Since Deck.draw removes from the end, store reversed order.
        table.deck = Deck(cards: cards.reversed())
    }
}
