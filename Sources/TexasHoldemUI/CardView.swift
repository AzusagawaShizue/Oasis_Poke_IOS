import SwiftUI
import TexasHoldem

public struct CardView: View {
    public let card: Card
    public init(card: Card) { self.card = card }
    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).fill(Color.white)
            VStack {
                Text(symbol(for: card.suit))
                Text(text(for: card.rank)).font(.headline)
            }
        }
        .frame(width: 44, height: 64)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray))
    }
    private func symbol(for suit: Suit) -> String {
        switch suit {
        case .clubs: return "♣︎"
        case .diamonds: return "♦︎"
        case .hearts: return "♥︎"
        case .spades: return "♠︎"
        }
    }
    private func text(for rank: Rank) -> String {
        switch rank {
        case .two: return "2"
        case .three: return "3"
        case .four: return "4"
        case .five: return "5"
        case .six: return "6"
        case .seven: return "7"
        case .eight: return "8"
        case .nine: return "9"
        case .ten: return "10"
        case .jack: return "J"
        case .queen: return "Q"
        case .king: return "K"
        case .ace: return "A"
        }
    }
}

