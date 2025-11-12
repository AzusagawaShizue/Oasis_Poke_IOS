import Foundation
import TexasHoldem

public protocol TestLogger {
    func start(caseName: String)
    func log(stepIndex: Int, message: String)
    func logState(prefix: String, table: Table)
    func logAssertion(result: Bool, details: String)
    func summary(total: Int, passed: Int, failed: Int)
    func end()
}

public final class ConsoleLogger: TestLogger {
    public init() {}
    public func start(caseName: String) { print("[CASE] \(caseName)") }
    public func log(stepIndex: Int, message: String) { print("[STEP \(stepIndex)] \(message)") }
    public func logState(prefix: String, table: Table) {
        let players = table.players.map { "\($0.id): stack=\($0.stack) committed=\($0.committed) round=\($0.roundCommitted)" }.joined(separator: ", ")
        let comm = table.community.map { "\($0.rank.rawValue)\($0.suit)" }.joined(separator: " ")
        print("[STATE] \(prefix) street=\(table.street) players=[\(players)] community=[\(comm)] toActIndex=\(table.players.indices.contains(table.players.count > 0 ? 0 : 0) ? 0 : -1)")
    }
    public func logAssertion(result: Bool, details: String) { print("[ASSERT] \(result ? "PASS" : "FAIL") \(details)") }
    public func summary(total: Int, passed: Int, failed: Int) { print("[SUMMARY] total=\(total) passed=\(passed) failed=\(failed)") }
    public func end() { print("[END]") }
}

public final class FileLogger: TestLogger {
    private let dir: URL
    private var textURL: URL?
    private var jsonlURL: URL?
    public init(baseDir: URL? = nil, caseName: String) {
        let base = baseDir ?? URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        self.dir = base.appendingPathComponent("Tests/Logs")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.textURL = dir.appendingPathComponent("\(caseName).log")
        self.jsonlURL = dir.appendingPathComponent("\(caseName).jsonl")
    }
    private func append(_ s: String) {
        guard let u = textURL else { return }
        let data = (s + "\n").data(using: .utf8)!
        if FileManager.default.fileExists(atPath: u.path) { try? FileHandle(forWritingTo: u).seekToEnd(); try? FileHandle(forWritingTo: u).write(data) }
        else { try? data.write(to: u) }
    }
    private func appendJSON(_ o: [String: Any]) {
        guard let u = jsonlURL else { return }
        if let d = try? JSONSerialization.data(withJSONObject: o, options: []) {
            let data = d + Data([0x0a])
            if FileManager.default.fileExists(atPath: u.path) { try? FileHandle(forWritingTo: u).seekToEnd(); try? FileHandle(forWritingTo: u).write(data) }
            else { try? data.write(to: u) }
        }
    }
    public func start(caseName: String) { append("[CASE] \(caseName)"); appendJSON(["type":"case","name":caseName]) }
    public func log(stepIndex: Int, message: String) { append("[STEP \(stepIndex)] \(message)"); appendJSON(["type":"step","index":stepIndex,"message":message]) }
    public func logState(prefix: String, table: Table) {
        let players = table.players.map { "\($0.id): stack=\($0.stack) committed=\($0.committed) round=\($0.roundCommitted)" }.joined(separator: ", ")
        let comm = table.community.map { "\($0.rank.rawValue)\(tableStreetSuit($0.suit))" }.joined(separator: " ")
        append("[STATE] \(prefix) street=\(table.street) players=[\(players)] community=[\(comm)] toActIndex=\(tableStreetToAct(table))")
        appendJSON(["type":"state","prefix":prefix])
    }
    public func logAssertion(result: Bool, details: String) { append("[ASSERT] \(result ? "PASS" : "FAIL") \(details)"); appendJSON(["type":"assert","pass":result,"details":details]) }
    public func summary(total: Int, passed: Int, failed: Int) { append("[SUMMARY] total=\(total) passed=\(passed) failed=\(failed)"); appendJSON(["type":"summary","total":total,"passed":passed,"failed":failed]) }
    public func end() { append("[END]"); appendJSON(["type":"end"]) }
    private func tableStreetSuit(_ s: Suit) -> String { switch s { case .hearts: return "h"; case .diamonds: return "d"; case .clubs: return "c"; case .spades: return "s" } }
    private func tableStreetToAct(_ t: Table) -> Int { return 0 }
}
