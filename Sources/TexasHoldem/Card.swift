import Foundation

public enum Suit: Int, CaseIterable, Codable {
    case clubs = 0
    case diamonds = 1
    case hearts = 2
    case spades = 3
}

public enum Rank: Int, CaseIterable, Codable {
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    case six = 6
    case seven = 7
    case eight = 8
    case nine = 9
    case ten = 10
    case jack = 11
    case queen = 12
    case king = 13
    case ace = 14
}

public struct Card: Equatable, Hashable, Codable {
    public let rank: Rank
    public let suit: Suit

    public init(rank: Rank, suit: Suit) {
        self.rank = rank
        self.suit = suit
    }
}

public struct Deck {
    private var cards: [Card]

    public init(shuffled: Bool = true) {
        var c: [Card] = []
        for s in Suit.allCases {
            for r in Rank.allCases {
                c.append(Card(rank: r, suit: s))
            }
        }
        cards = shuffled ? c.shuffled() : c
    }

    public init(cards: [Card]) {
        self.cards = cards
    }

    public mutating func draw() -> Card? {
        if cards.isEmpty { return nil }
        return cards.removeLast()
    }

    public var count: Int { cards.count }
}
