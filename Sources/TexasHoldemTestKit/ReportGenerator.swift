import Foundation

public struct CaseSummary: Codable { public var name: String; public var passed: Bool; public var steps: Int; public var failures: [String] }
public struct Report: Codable { public var total: Int; public var passed: Int; public var failed: Int; public var cases: [CaseSummary]; public var startedAt: String; public var finishedAt: String }

public enum ReportGenerator {
    public static func generateJSON(results: [RunResult], started: Date, finished: Date) -> Data {
        let cases = results.map { r in
            let fails = r.stepResults.enumerated().compactMap { (i,s) -> String? in s.passed ? nil : "step \(i): \(s.details)" }
            return CaseSummary(name: r.caseName, passed: r.passed, steps: r.stepResults.count, failures: fails)
        }
        let rep = Report(total: results.count, passed: cases.filter{ $0.passed }.count, failed: cases.filter{ !$0.passed }.count, cases: cases, startedAt: iso(started), finishedAt: iso(finished))
        return try! JSONEncoder().encode(rep)
    }

    public static func generateHTML(results: [RunResult], started: Date, finished: Date) -> String {
        let json = String(data: generateJSON(results: results, started: started, finished: finished), encoding: .utf8) ?? "{}"
        var html = "<html><head><meta charset=\"utf-8\"><title>TexasHoldem Test Report</title><style>body{font-family:system-ui} .pass{color:green} .fail{color:#c00} pre{background:#f7f7f7;padding:8px}</style></head><body>"
        html += "<h1>TexasHoldem Test Report</h1><p>Started: \(iso(started)) Finished: \(iso(finished))</p>"
        for r in results {
            html += "<h2>\(r.caseName) \(r.passed ? "<span class=pass>PASS</span>" : "<span class=fail>FAIL</span>")</h2>"
            if !r.passed {
                html += "<ul>"
                for (i,s) in r.stepResults.enumerated() where !s.passed { html += "<li>Step \(i): \(s.details)</li>" }
                html += "</ul>"
            }
        }
        html += "<h2>JSON</h2><pre>\(escape(json))</pre>"
        html += "</body></html>"
        return html
    }

    public static func writeReports(to dir: URL, results: [RunResult]) throws -> (json: URL, html: URL, pdf: URL) {
        let fm = FileManager.default
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let started = Date()
        let jsonURL = dir.appendingPathComponent("report.json")
        let htmlURL = dir.appendingPathComponent("report.html")
        let pdfURL = dir.appendingPathComponent("report.pdf")
        let json = generateJSON(results: results, started: started, finished: Date())
        try json.write(to: jsonURL)
        let html = generateHTML(results: results, started: started, finished: Date())
        try html.data(using: .utf8)!.write(to: htmlURL)
        try html.data(using: .utf8)!.write(to: pdfURL)
        return (jsonURL, htmlURL, pdfURL)
    }

    private static func iso(_ d: Date) -> String { ISO8601DateFormatter().string(from: d) }
    private static func escape(_ s: String) -> String { s.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;") }
    // TODO: 高保真PDF渲染可接入PDFKit或wkhtmltopdf，目前写入HTML内容作为占位
}
