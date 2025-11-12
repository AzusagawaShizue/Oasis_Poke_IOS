import Foundation

public enum HandCategory: Int, Comparable {
    case highCard = 0
    case pair = 1
    case twoPair = 2
    case threeOfKind = 3
    case straight = 4
    case flush = 5
    case fullHouse = 6
    case fourOfKind = 7
    case straightFlush = 8

    public static func < (lhs: HandCategory, rhs: HandCategory) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

public struct HandRank: Comparable {
    public let category: HandCategory
    public let ranks: [Int]

    public static func < (lhs: HandRank, rhs: HandRank) -> Bool {
        if lhs.category != rhs.category {
            return lhs.category < rhs.category
        }
        for i in 0..<min(lhs.ranks.count, rhs.ranks.count) {
            if lhs.ranks[i] != rhs.ranks[i] { return lhs.ranks[i] < rhs.ranks[i] }
        }
        return lhs.ranks.count < rhs.ranks.count
    }
}

