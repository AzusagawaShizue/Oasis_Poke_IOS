import XCTest
@testable import TexasHoldem

final class HandEvaluatorTests: XCTestCase {
    func c(_ r: Rank, _ s: Suit) -> Card { Card(rank: r, suit: s) }

    func testStraightFlush() {
        let cards = [
            c(.ten, .hearts), c(.jack, .hearts), c(.queen, .hearts), c(.king, .hearts), c(.ace, .hearts),
            c(.two, .clubs), c(.three, .diamonds)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .straightFlush)
        XCTAssertEqual(rank.ranks.first, 14)
    }

    func testFourOfKind() {
        let cards = [
            c(.nine, .clubs), c(.nine, .diamonds), c(.nine, .hearts), c(.nine, .spades),
            c(.ace, .hearts), c(.king, .clubs), c(.two, .spades)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .fourOfKind)
        XCTAssertEqual(rank.ranks[0], 9)
    }

    func testFullHouse() {
        let cards = [
            c(.three, .clubs), c(.three, .diamonds), c(.three, .hearts),
            c(.king, .spades), c(.king, .clubs), c(.two, .hearts), c(.four, .hearts)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .fullHouse)
        XCTAssertEqual(rank.ranks, [3, 13])
    }

    func testFlush() {
        let cards = [
            c(.two, .spades), c(.five, .spades), c(.nine, .spades), c(.queen, .spades), c(.king, .spades),
            c(.three, .clubs), c(.four, .hearts)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .flush)
        XCTAssertEqual(rank.ranks.first, 13)
    }

    func testStraightWheel() {
        let cards = [
            c(.ace, .clubs), c(.two, .hearts), c(.three, .spades), c(.four, .diamonds), c(.five, .clubs),
            c(.king, .hearts), c(.queen, .clubs)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .straight)
        XCTAssertEqual(rank.ranks.first, 5)
    }

    func testThreeOfKind() {
        let cards = [
            c(.seven, .clubs), c(.seven, .diamonds), c(.seven, .hearts),
            c(.ace, .spades), c(.king, .clubs), c(.two, .hearts), c(.four, .hearts)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .threeOfKind)
        XCTAssertEqual(rank.ranks[0], 7)
    }

    func testTwoPair() {
        let cards = [
            c(.ace, .clubs), c(.ace, .hearts), c(.king, .spades), c(.king, .clubs),
            c(.two, .hearts), c(.three, .diamonds), c(.four, .hearts)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .twoPair)
        XCTAssertEqual(rank.ranks[0], 14)
        XCTAssertEqual(rank.ranks[1], 13)
    }

    func testPair() {
        let cards = [
            c(.queen, .clubs), c(.queen, .hearts), c(.king, .spades), c(.nine, .clubs),
            c(.two, .hearts), c(.three, .diamonds), c(.four, .hearts)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .pair)
        XCTAssertEqual(rank.ranks[0], 12)
    }

    func testHighCard() {
        let cards = [
            c(.ace, .clubs), c(.king, .hearts), c(.nine, .spades), c(.eight, .clubs),
            c(.two, .hearts), c(.three, .diamonds), c(.four, .hearts)
        ]
        let rank = HandEvaluator.evaluateSeven(cards)
        XCTAssertEqual(rank.category, .highCard)
        XCTAssertEqual(rank.ranks.first, 14)
    }
}

