import XCTest
@testable import TexasHoldem

final class FlowEngineTests: XCTestCase {
    func testPreflopFlowThenFlop() {
        let p1 = Player(id: "A", seat: 0, stack: 1000)
        let p2 = Player(id: "B", seat: 1, stack: 1000)
        let engine = TableEngine(players: [p1,p2], dealerIndex: 0, smallBlind: 5, bigBlind: 10, rules: BettingRules(minRaise: 10, bigBlind: 10))
        engine.startHand()
        XCTAssertEqual(engine.table.players[0].hole.count, 2)
        XCTAssertEqual(engine.table.players[1].hole.count, 2)
        _ = engine.applyAction(playerIndex: engine.toActIndex, type: .call)
        _ = engine.applyAction(playerIndex: engine.toActIndex, type: .check)
        engine.advanceStreetIfRoundClosed()
        XCTAssertEqual(engine.table.street, .flop)
        XCTAssertEqual(engine.table.community.count, 3)
    }

    func testRaiseValidation() {
        let p1 = Player(id: "A", seat: 0, stack: 1000)
        let p2 = Player(id: "B", seat: 1, stack: 1000)
        let engine = TableEngine(players: [p1,p2], dealerIndex: 0, smallBlind: 5, bigBlind: 10, rules: BettingRules(minRaise: 10, bigBlind: 10))
        engine.startHand()
        let r = engine.applyAction(playerIndex: engine.toActIndex, type: .raise(20))
        XCTAssertTrue(r.applied)
    }
}
