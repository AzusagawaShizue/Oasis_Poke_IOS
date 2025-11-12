import XCTest
import Combine
@testable import TexasHoldem

@available(macOS 10.15, iOS 13.0, *)
final class StoreTests: XCTestCase {
    final class MockRealtime: Realtime {
        weak var delegate: RealtimeDelegate?
        func connect() { delegate?.didChange(state: .connected) }
        func disconnect() { delegate?.didChange(state: .disconnected) }
        func send(intent: ClientIntent) { _ = intent }
        func emit(_ event: ServerEvent) { delegate?.didReceive(event: event) }
    }

    func testReceiveTableUpdate() {
        let rt = MockRealtime()
        let store = TexasHoldemStore(realtime: rt)
        XCTAssertEqual(store.connection, .disconnected)
        store.connect()
        XCTAssertEqual(store.connection, .connected)
        let state = TableState(dealerIndex: 0, smallBlind: 5, bigBlind: 10, street: .flop, community: [], players: [])
        rt.emit(.tableUpdate(state))
        XCTAssertEqual(store.table?.street, .flop)
    }

    func testReceivePayouts() {
        let rt = MockRealtime()
        let store = TexasHoldemStore(realtime: rt)
        rt.emit(.payouts([Payout(id: "A", amount: 100)]))
        XCTAssertEqual(store.payouts.first?.amount, 100)
    }

    func testStartGameMyTurn() {
        let rt = MockRealtime()
        let store = TexasHoldemStore(realtime: rt)
        store.startGame()
        let mySeat = store.table?.players.first(where: { $0.id == "A" })?.seat
        XCTAssertEqual(store.toActSeat, mySeat)
    }

    func testNotTurnActionIgnored() {
        let rt = MockRealtime()
        let store = TexasHoldemStore(realtime: rt)
        store.startGame()
        store.onAction(kind: "call", amount: nil)
        store.onAction(kind: "call", amount: nil)
        XCTAssertEqual(store.message, "未到你行动")
    }
}
