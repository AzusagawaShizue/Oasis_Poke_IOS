import XCTest
@testable import TexasHoldemTestKit

final class LoadAndRunTests: XCTestCase {
    func writeCase(_ name: String, content: String) -> URL {
        let dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("th_cases")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent(name)
        try! content.data(using: .utf8)!.write(to: url)
        return url
    }

    func testRunNormalCase() throws {
        let json = """
        {
          "meta": {"name": "basic", "description": "normal"},
          "initial": {
            "dealerIndex": 0, "smallBlind": 5, "bigBlind": 10,
            "players": [{"id":"A","seat":0,"stack":100},{"id":"B","seat":1,"stack":100}],
            "deckStrings": ["Ah","Kh","Qh","Jh","Th","2c","3d","4s","5c","6d"]
          },
          "steps": [
            {"type": "action", "payload": {"actorId": "B", "type": "call"}},
            {"type": "action", "payload": {"actorId": "A", "type": "check"}},
            {"type": "checkpoint", "payload": {"expected": {"street": 1, "community": ["2c","3d","4s"]}}}
          ]
        }
        """
        let url = writeCase("basic.json", content: json)
        let runner = TestRunner()
        let result = try runner.run(url: url, logger: ConsoleLogger())
        XCTAssertTrue(result.passed)
    }

    func testInvalidRaiseCase() throws {
        let json = """
        {
          "meta": {"name": "invalid_raise", "description": "exception"},
          "initial": {
            "dealerIndex": 0, "smallBlind": 5, "bigBlind": 10,
            "players": [{"id":"A","seat":0,"stack":100},{"id":"B","seat":1,"stack":100}]
          },
          "steps": [
            {"type": "action", "payload": {"actorId": "A", "type": "raise", "amount": 5}},
            {"type": "checkpoint", "payload": {"expected": {"street": 0}}}
          ]
        }
        """
        let url = writeCase("invalid_raise.json", content: json)
        let runner = TestRunner()
        let result = try runner.run(url: url, logger: ConsoleLogger())
        XCTAssertTrue(result.stepResults.first?.passed == false)
    }
}
