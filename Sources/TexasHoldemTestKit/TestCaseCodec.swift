import Foundation

public protocol TestCaseCodec {
    func load(from url: URL) throws -> TestCase
    func save(_ testCase: TestCase, to url: URL) throws
}

public final class JSONCodec: TestCaseCodec {
    public init() {}
    public func load(from url: URL) throws -> TestCase {
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(TestCase.self, from: data)
    }
    public func save(_ testCase: TestCase, to url: URL) throws {
        let data = try JSONEncoder().encode(testCase)
        try data.write(to: url)
    }
}

public final class YAMLCodec: TestCaseCodec {
    public init() {}
    public func load(from url: URL) throws -> TestCase {
        let data = try Data(contentsOf: url)
        // 简化支持：若内容本身是JSON（YAML的flow风格与JSON兼容），直接按JSON解析
        if let s = String(data: data, encoding: .utf8) {
            let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.first == "{" { // 兼容flow风格
                let jdata = Data(trimmed.utf8)
                return try JSONDecoder().decode(TestCase.self, from: jdata)
            }
        }
        throw NSError(domain: "YAMLCodec", code: 1, userInfo: [NSLocalizedDescriptionKey: "不支持的YAML格式：请使用flow风格（与JSON兼容）的YAML或改用JSON/XML文件"])
    }
    public func save(_ testCase: TestCase, to url: URL) throws {
        // 以JSON兼容的flow风格保存
        let data = try JSONEncoder().encode(testCase)
        try data.write(to: url)
    }
}

public final class XMLCodec: TestCaseCodec {
    public init() {}
    public func load(from url: URL) throws -> TestCase {
        let data = try Data(contentsOf: url)
        var format = PropertyListSerialization.PropertyListFormat.xml
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: &format)
        let json = try JSONSerialization.data(withJSONObject: plist, options: [])
        return try JSONDecoder().decode(TestCase.self, from: json)
    }
    public func save(_ testCase: TestCase, to url: URL) throws {
        let json = try JSONEncoder().encode(testCase)
        let obj = try JSONSerialization.jsonObject(with: json, options: [])
        let pdata = try PropertyListSerialization.data(fromPropertyList: obj, format: .xml, options: 0)
        try pdata.write(to: url)
    }
}
