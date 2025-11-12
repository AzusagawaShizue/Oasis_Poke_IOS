import Foundation

public enum ActionType {
    case fold
    case check
    case call
    case bet(Int)
    case raise(Int)
}

public struct ActionResult {
    public var applied: Bool
    public var error: String?
    public init(applied: Bool, error: String? = nil) { self.applied = applied; self.error = error }
}

public struct BettingRules {
    public var minRaise: Int
    public var bigBlind: Int
    public init(minRaise: Int, bigBlind: Int) { self.minRaise = minRaise; self.bigBlind = bigBlind }
}

public extension Table {
    mutating func applyBlinds() {
        let sbIndex = (dealerIndex + 1) % players.count
        let bbIndex = (dealerIndex + 2) % players.count
        charge(index: sbIndex, amount: smallBlind)
        charge(index: bbIndex, amount: bigBlind)
    }

    mutating func charge(index: Int, amount: Int) {
        var p = players[index]
        let pay = min(amount, p.stack)
        p.stack -= pay
        p.committed += pay
        if p.stack == 0 { p.allIn = true }
        players[index] = p
    }

    mutating func applyAction(playerIndex: Int, type: ActionType, rules: BettingRules) -> ActionResult {
        var p = players[playerIndex]
        if p.folded || p.allIn { return ActionResult(applied: false, error: "invalid_state") }
        switch type {
        case .fold:
            p.folded = true
            players[playerIndex] = p
            return ActionResult(applied: true, error: nil)
        case .check:
            return ActionResult(applied: true, error: nil)
        case .call:
            let target = players.map { $0.committed }.max() ?? 0
            let need = max(0, target - p.committed)
            charge(index: playerIndex, amount: need)
            return ActionResult(applied: true, error: nil)
        case .bet(let amt):
            if amt < rules.bigBlind { return ActionResult(applied: false, error: "bet_too_small") }
            let target = (players.map { $0.committed }.max() ?? 0)
            if target > 0 { return ActionResult(applied: false, error: "cannot_bet_after_raise") }
            charge(index: playerIndex, amount: amt)
            return ActionResult(applied: true, error: nil)
        case .raise(let toAmt):
            let current = players.map { $0.committed }.max() ?? 0
            let diff = toAmt - current
            if diff < rules.minRaise { return ActionResult(applied: false, error: "raise_too_small") }
            let need = max(0, toAmt - p.committed)
            charge(index: playerIndex, amount: need)
            return ActionResult(applied: true, error: nil)
        }
    }
}
