import Foundation
import TexasHoldemTestKit

let base = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let batch = BatchRunner()
do {
    let started = Date()
    let results = try batch.runAllCases(baseDir: base) { caseName in FileLogger(caseName: caseName) }
    let reportsDir = base.appendingPathComponent("Reports").appendingPathComponent(ISO8601DateFormatter().string(from: started))
    _ = try ReportGenerator.writeReports(to: reportsDir, results: results)
    print("Reports written to \(reportsDir.path)")
    let total = results.count
    let passed = results.filter{ $0.passed }.count
    print("Summary: total=\(total) passed=\(passed) failed=\(total - passed)")
} catch {
    fputs("TestKitCLI error: \(error)\n", stderr)
    exit(1)
}

