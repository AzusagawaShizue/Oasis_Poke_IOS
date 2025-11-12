import Foundation

public struct PlayerState: Codable, Hashable {
    public var id: String
    public var seat: Int
    public var stack: Int
    public var committed: Int
    public var folded: Bool
    public var allIn: Bool
    public var hole: [Card]?
}

public struct TableState: Codable, Hashable {
    public var dealerIndex: Int
    public var smallBlind: Int
    public var bigBlind: Int
    public var street: Street
    public var community: [Card]
    public var players: [PlayerState]
}

public struct Payout: Codable, Hashable { public var id: String; public var amount: Int }

public enum ClientIntent: Codable {
    case sit(SitPayload)
    case leave(LeavePayload)
    case action(Action)
    case heartbeat(Heartbeat)

    public struct SitPayload: Codable { public var id: String; public var buyIn: Int; public init(id: String, buyIn: Int) { self.id = id; self.buyIn = buyIn } }
    public struct LeavePayload: Codable { public var id: String; public init(id: String) { self.id = id } }
    public struct ActionPayload: Codable { public var kind: String; public var amount: Int?; public init(kind: String, amount: Int?) { self.kind = kind; self.amount = amount } }
    public struct Action: Codable { public var id: String; public var payload: ActionPayload; public init(id: String, payload: ActionPayload) { self.id = id; self.payload = payload } }
    public struct Heartbeat: Codable { public var seq: Int; public init(seq: Int) { self.seq = seq } }

    private enum CodingKeys: String, CodingKey { case t, p }
    private enum Kind: String, Codable { case sit, leave, action, heartbeat }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .sit(payload):
            try c.encode(Kind.sit, forKey: .t)
            try c.encode(payload, forKey: .p)
        case let .leave(payload):
            try c.encode(Kind.leave, forKey: .t)
            try c.encode(payload, forKey: .p)
        case let .action(payload):
            try c.encode(Kind.action, forKey: .t)
            try c.encode(payload, forKey: .p)
        case let .heartbeat(payload):
            try c.encode(Kind.heartbeat, forKey: .t)
            try c.encode(payload, forKey: .p)
        }
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try c.decode(Kind.self, forKey: .t)
        switch kind {
        case .sit:
            self = .sit(try c.decode(SitPayload.self, forKey: .p))
        case .leave:
            self = .leave(try c.decode(LeavePayload.self, forKey: .p))
        case .action:
            self = .action(try c.decode(Action.self, forKey: .p))
        case .heartbeat:
            self = .heartbeat(try c.decode(Heartbeat.self, forKey: .p))
        }
    }
}

public enum ServerEvent: Codable {
    case tableUpdate(TableState)
    case streetChanged(Street)
    case payouts([Payout])
    case ack(seq: Int)

    private enum CodingKeys: String, CodingKey { case t, p }
    private enum Kind: String, Codable { case tableUpdate, streetChanged, payouts, ack }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .tableUpdate(state):
            try c.encode(Kind.tableUpdate, forKey: .t)
            try c.encode(state, forKey: .p)
        case let .streetChanged(street):
            try c.encode(Kind.streetChanged, forKey: .t)
            try c.encode(street, forKey: .p)
        case let .payouts(pay):
            try c.encode(Kind.payouts, forKey: .t)
            try c.encode(pay, forKey: .p)
        case let .ack(seq):
            try c.encode(Kind.ack, forKey: .t)
            try c.encode(seq, forKey: .p)
        }
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try c.decode(Kind.self, forKey: .t)
        switch kind {
        case .tableUpdate:
            self = .tableUpdate(try c.decode(TableState.self, forKey: .p))
        case .streetChanged:
            self = .streetChanged(try c.decode(Street.self, forKey: .p))
        case .payouts:
            self = .payouts(try c.decode([Payout].self, forKey: .p))
        case .ack:
            self = .ack(seq: try c.decode(Int.self, forKey: .p))
        }
    }
}
