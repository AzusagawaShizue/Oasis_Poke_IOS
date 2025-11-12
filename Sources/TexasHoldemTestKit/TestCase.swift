import Foundation
import TexasHoldem

public struct TestCase: Codable {
    public var meta: Meta
    public var initial: InitialState
    public var steps: [Step]
    public var final: FinalExpectation?
}

public struct Meta: Codable { public var name: String; public var description: String? }

public struct InitialState: Codable {
    public var dealerIndex: Int
    public var smallBlind: Int
    public var bigBlind: Int
    public var players: [PlayerSeed]
    public var deckStrings: [String]?
}

public struct PlayerSeed: Codable { public var id: String; public var seat: Int; public var stack: Int }

public enum Step: Codable {
    case action(ActionStep)
    case checkpoint(Checkpoint)

    private enum CodingKeys: String, CodingKey { case type, payload }
    private enum Kind: String, Codable { case action, checkpoint }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let k = try c.decode(Kind.self, forKey: .type)
        switch k {
        case .action: self = .action(try c.decode(ActionStep.self, forKey: .payload))
        case .checkpoint: self = .checkpoint(try c.decode(Checkpoint.self, forKey: .payload))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .action(let a):
            try c.encode(Kind.action, forKey: .type)
            try c.encode(a, forKey: .payload)
        case .checkpoint(let cp):
            try c.encode(Kind.checkpoint, forKey: .type)
            try c.encode(cp, forKey: .payload)
        }
    }
}

public struct ActionStep: Codable { public var actorId: String; public var type: String; public var amount: Int? }

public struct Checkpoint: Codable { public var expected: ExpectedState }

public struct ExpectedState: Codable {
    public var street: Street?
    public var community: [String]?
    public var toActId: String?
    public var stacks: [String: Int]?
    public var committed: [String: Int]?
    public var payouts: [Payout]?
}

public struct FinalExpectation: Codable { public var payouts: [Payout] }

