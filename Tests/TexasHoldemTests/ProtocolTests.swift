import XCTest
@testable import TexasHoldem

final class ProtocolTests: XCTestCase {
    func testClientIntentEncodingDecoding() throws {
        let sit = ClientIntent.sit(.init(id: "p1", buyIn: 1000))
        let data = try JSONEncoder().encode(sit)
        let decoded = try JSONDecoder().decode(ClientIntent.self, from: data)
        switch decoded {
        case .sit(let payload):
            XCTAssertEqual(payload.id, "p1")
            XCTAssertEqual(payload.buyIn, 1000)
        default:
            XCTFail("wrong case")
        }
    }

    func testServerEventEncodingDecoding() throws {
        let state = TableState(dealerIndex: 0, smallBlind: 5, bigBlind: 10, street: .flop, community: [Card(rank: .ace, suit: .spades)], players: [])
        let event = ServerEvent.tableUpdate(state)
        let data = try JSONEncoder().encode(event)
        let decoded = try JSONDecoder().decode(ServerEvent.self, from: data)
        switch decoded {
        case .tableUpdate(let s):
            XCTAssertEqual(s.street, .flop)
            XCTAssertEqual(s.community.first?.rank, .ace)
        default:
            XCTFail("wrong case")
        }
    }
}

