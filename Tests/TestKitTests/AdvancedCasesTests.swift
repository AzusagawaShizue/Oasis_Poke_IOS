import XCTest
@testable import TexasHoldemTestKit

final class AdvancedCasesTests: XCTestCase {
    func write(_ name: String, _ content: String) -> URL {
        let dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("th_cases_adv")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent(name)
        try! content.data(using: .utf8)!.write(to: url)
        return url
    }

    func testYAMLFlowStyle() throws {
        let yaml = """
        {"meta":{"name":"yaml_flow"},"initial":{"dealerIndex":0,"smallBlind":5,"bigBlind":10,"players":[{"id":"A","seat":0,"stack":100},{"id":"B","seat":1,"stack":100}]},"steps":[{"type":"action","payload":{"actorId":"B","type":"call"}},{"type":"action","payload":{"actorId":"A","type":"check"}},{"type":"checkpoint","payload":{"expected":{"street":1}}}]}
        """
        let url = write("case.yaml", yaml)
        let runner = TestRunner(codec: YAMLCodec())
        let result = try runner.run(url: url, logger: ConsoleLogger())
        XCTAssertTrue(result.passed)
    }

    func testXMLCodec() throws {
        let json = """
        {"meta":{"name":"xml_case"},"initial":{"dealerIndex":0,"smallBlind":5,"bigBlind":10,"players":[{"id":"A","seat":0,"stack":100},{"id":"B","seat":1,"stack":100}]},"steps":[{"type":"action","payload":{"actorId":"B","type":"call"}},{"type":"action","payload":{"actorId":"A","type":"check"}},{"type":"checkpoint","payload":{"expected":{"street":1}}}]}
        """
        let jurl = write("xml_case.json", json)
        // 转换为XML plist存储
        let tc = try JSONCodec().load(from: jurl)
        let xmlURL = write("xml_case.xml", "")
        try XMLCodec().save(tc, to: xmlURL)
        let result = try TestRunner(codec: XMLCodec()).run(url: xmlURL, logger: ConsoleLogger())
        XCTAssertTrue(result.passed)
    }

    func testAllFoldWin() throws {
        let base = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let url = base.appendingPathComponent("Tests/Cases/boundary/all_fold.json")
        let res = try TestRunner().run(url: url, logger: FileLogger(caseName: "all_fold_json"))
        XCTAssertTrue(res.passed)
    }

    func testTimeoutAsFold() throws {
        let base = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let url = base.appendingPathComponent("Tests/Cases/boundary/timeout.yaml")
        let res = try TestRunner(codec: YAMLCodec()).run(url: url, logger: FileLogger(caseName: "timeout_yaml"))
        XCTAssertTrue(res.passed)
    }

    func testSidepotsJSONAndYAML() throws {
        let base = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let jurl = base.appendingPathComponent("Tests/Cases/normal/sidepots.json")
        let yurl = base.appendingPathComponent("Tests/Cases/normal/sidepots.yaml")
        let jr = try TestRunner().run(url: jurl, logger: FileLogger(caseName: "sidepots_json"))
        let yr = try TestRunner(codec: YAMLCodec()).run(url: yurl, logger: FileLogger(caseName: "sidepots_yaml"))
        XCTAssertEqual(jr.stepResults.count, 4)
        XCTAssertEqual(yr.stepResults.count, 4)
    }

    func testSidepotsPayoutCase() throws {
        let base = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let url = base.appendingPathComponent("Tests/Cases/betting/sidepots_payout.json")
        let result = try TestRunner().run(url: url, logger: ConsoleLogger())
        XCTAssertTrue(result.passed)
    }
}
