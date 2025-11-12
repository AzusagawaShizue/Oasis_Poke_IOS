import Foundation

public enum Street: Int, Codable {
    case preflop = 0
    case flop = 1
    case turn = 2
    case river = 3
    case showdown = 4
}

public enum GameState: Int, Codable {
    case idle = 0
    case preflopDeal
    case preflopBet
    case flopDeal
    case flopBet
    case turnDeal
    case turnBet
    case riverDeal
    case riverBet
    case showdown
    case handEnd
}

public struct Player: Identifiable, Hashable {
    public let id: String
    public var seat: Int
    public var stack: Int
    public var hole: [Card]
    public var folded: Bool
    public var allIn: Bool
    public var committed: Int
    public var roundCommitted: Int

    public init(id: String, seat: Int, stack: Int) {
        self.id = id
        self.seat = seat
        self.stack = stack
        self.hole = []
        self.folded = false
        self.allIn = false
        self.committed = 0
        self.roundCommitted = 0
    }
}

public struct Pot: Hashable {
    public var amount: Int
    public var eligible: Set<String>
}
