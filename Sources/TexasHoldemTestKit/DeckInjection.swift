import Foundation
import TexasHoldem

public enum CardCodec {
    public static func parse(_ s: String) -> Card? {
        guard let last = s.last else { return nil }
        let suitChar = last
        let rankStr = String(s.dropLast())
        let suit: Suit?
        switch suitChar.lowercased() {
        case "h": suit = .hearts
        case "d": suit = .diamonds
        case "c": suit = .clubs
        case "s": suit = .spades
        default: suit = nil
        }
        guard let su = suit else { return nil }
        let rank: Rank?
        switch rankStr.uppercased() {
        case "A": rank = .ace
        case "K": rank = .king
        case "Q": rank = .queen
        case "J": rank = .jack
        case "T", "10": rank = .ten
        case "9": rank = .nine
        case "8": rank = .eight
        case "7": rank = .seven
        case "6": rank = .six
        case "5": rank = .five
        case "4": rank = .four
        case "3": rank = .three
        case "2": rank = .two
        default: rank = nil
        }
        guard let ra = rank else { return nil }
        return Card(rank: ra, suit: su)
    }
}

public enum DeckInjector {
    public static func apply(strings: [String], to engine: TableEngine) {
        let cards = strings.compactMap { CardCodec.parse($0) }
        engine.useDeck(cards: cards)
    }
}

