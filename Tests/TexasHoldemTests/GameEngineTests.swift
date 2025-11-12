import XCTest
@testable import TexasHoldem

final class GameEngineTests: XCTestCase {
    func testSidePotsDistribution() {
        var p1 = Player(id: "A", seat: 0, stack: 0)
        var p2 = Player(id: "B", seat: 1, stack: 0)
        var p3 = Player(id: "C", seat: 2, stack: 0)
        p1.committed = 50
        p2.committed = 200
        p3.committed = 200
        p1.allIn = true

        let folded: Set<String> = []
        let pots = PotManager.computePots(contributions: ["A":50, "B":200, "C":200], folded: folded, allInCaps: ["A":50])
        XCTAssertEqual(pots.count, 2)
        XCTAssertEqual(pots[0].amount, 150)
        XCTAssertEqual(pots[1].amount, 300)
    }

    func testShowdownWinner() {
        var table = Table(players: [
            Player(id: "A", seat: 0, stack: 1000),
            Player(id: "B", seat: 1, stack: 1000)
        ], dealerIndex: 0, smallBlind: 5, bigBlind: 10, shuffled: false)
        table.dealHole()
        table.community = [
            Card(rank: .ten, suit: .hearts),
            Card(rank: .jack, suit: .hearts),
            Card(rank: .queen, suit: .hearts),
            Card(rank: .king, suit: .hearts),
            Card(rank: .ace, suit: .hearts)
        ]
        table.players[0].hole = [Card(rank: .two, suit: .clubs), Card(rank: .three, suit: .diamonds)]
        table.players[1].hole = [Card(rank: .four, suit: .clubs), Card(rank: .five, suit: .diamonds)]
        table.players[0].committed = 100
        table.players[1].committed = 100
        let payouts = table.showdownPayouts()
        XCTAssertEqual(payouts.count, 1)
        XCTAssertEqual(payouts[0].amount, 200)
    }
}
