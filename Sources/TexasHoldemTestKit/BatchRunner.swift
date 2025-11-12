import Foundation

public final class BatchRunner {
    public init() {}
    public func runAllCases(baseDir: URL, loggerFactory: (String) -> TestLogger = { FileLogger(caseName: $0) }) throws -> [RunResult] {
        let fm = FileManager.default
        var results: [RunResult] = []
        let casesDir = baseDir.appendingPathComponent("Tests/Cases")
        let enumerator = fm.enumerator(at: casesDir, includingPropertiesForKeys: nil)!
        for case let url as URL in enumerator {
            let ext = url.pathExtension.lowercased()
            guard ["json","yaml","yml","xml"].contains(ext) else { continue }
            let codec: TestCaseCodec
            switch ext { case "json": codec = JSONCodec(); case "yaml", "yml": codec = YAMLCodec(); case "xml": codec = XMLCodec(); default: continue }
            let name = url.deletingPathExtension().lastPathComponent
            let logger = loggerFactory(name)
            let runner = TestRunner(codec: codec)
            let res = try runner.run(url: url, logger: logger)
            results.append(res)
        }
        return results
    }
}

