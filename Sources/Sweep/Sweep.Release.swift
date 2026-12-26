internal import Byte
internal import NIST_FIPS_180
import Product_Macro
public import Version

extension Sweep {
    @Memberwise
    public struct Release: Hashable, Sendable {
        public var organization: String
        public var versions: Versions
    }
}

extension Sweep.Release {
    public static var measured: Self {
        .init(organization: "rule-codes", versions: .equal(.init(major: 0, minor: 1, patch: 0)))
    }

    public init(
        organization: String,
        releasing: [String: Version.Semantic],
        released: [String: Version.Semantic]
    ) {
        var versions: [String: Version.Semantic] = [:]
        for (name, version) in released { versions[name.lowercased()] = version }
        for (name, version) in releasing { versions[name.lowercased()] = version }
        self.init(organization: organization, versions: .each(versions))
    }

    public func version(of name: String) throws(Error) -> Version.Semantic {
        switch versions {
        case .equal(let version):
            return version

        case .each(let versions):
            guard let version = versions[name.lowercased()] else { throw .missing("\(organization)/\(name)") }
            return version
        }
    }

    public static func requirement(_ version: Version.Semantic) -> String {
        version.phase == .initial ? ".upToNextMinor(from: \"\(version)\")" : "from: \"\(version)\""
    }

    public static func breaks(_ earlier: Version.Semantic, in later: Version.Semantic) -> Bool {
        later.major != earlier.major || (earlier.phase == .initial && later.minor != earlier.minor)
    }

    public func manifest(_ text: String) throws(Error) -> String {
        let bytes = Array(text.utf8)
        let call = Array(".package(".utf8)
        var output: [UInt8] = []
        output.reserveCapacity(bytes.count)
        var index = 0
        while index < bytes.count {
            guard Self.has(call, in: bytes, at: index) else {
                output.append(bytes[index])
                index += 1
                continue
            }
            let end = Self.end(ofCallAt: index + call.count, in: bytes)
            output += try dependency(Array(bytes[index..<end]))
            index = end
        }
        return String(decoding: output, as: UTF8.self)
    }

    private func dependency(_ call: [UInt8]) throws(Error) -> [UInt8] {
        let owner = "\(organization.lowercased())/"
        let named = Sweep.Manifests.repositories(namedIn: String(decoding: call, as: UTF8.self))
        guard let repository = named.lazy.filter({ $0.hasPrefix(owner) }).min() else { return call }
        let label = Array("branch:".utf8)
        var index = 0
        while index < call.count {
            if call[index] == UInt8(ascii: "\"") {
                index = Self.end(ofStringAt: index + 1, in: call)
                continue
            }
            guard Self.has(label, in: call, at: index) else {
                index += 1
                continue
            }
            var value = index + label.count
            while value < call.count, call[value] == UInt8(ascii: " ") || call[value] == UInt8(ascii: "\n") || call[value] == UInt8(ascii: "\t") {
                value += 1
            }
            guard value < call.count, call[value] == UInt8(ascii: "\"") else { return call }
            let end = Self.end(ofStringAt: value + 1, in: call)
            let requirement = Self.requirement(try version(of: String(repository.dropFirst(owner.count))))
            return Array(call[..<index]) + Array(requirement.utf8) + Array(call[end...])
        }
        return call
    }

    private static func has(_ word: [UInt8], in bytes: [UInt8], at index: Int) -> Bool {
        index + word.count <= bytes.count && Array(bytes[index..<(index + word.count)]) == word
    }

    private static func end(ofStringAt start: Int, in bytes: [UInt8]) -> Int {
        var index = start
        while index < bytes.count {
            if bytes[index] == UInt8(ascii: "\\") {
                index += 2
                continue
            }
            if bytes[index] == UInt8(ascii: "\"") { return index + 1 }
            index += 1
        }
        return bytes.count
    }

    private static func end(ofCallAt start: Int, in bytes: [UInt8]) -> Int {
        var depth = 1
        var index = start
        while index < bytes.count {
            switch bytes[index] {
            case UInt8(ascii: "\""):
                index = end(ofStringAt: index + 1, in: bytes)
                continue

            case UInt8(ascii: "("):
                depth += 1

            case UInt8(ascii: ")"):
                depth -= 1
                if depth == 0 { return index + 1 }

            default:
                break
            }
            index += 1
        }
        return bytes.count
    }
}

extension Sweep.Release {
    public func content(tree: String, manifests: [(name: String, text: String)]) throws(Error) -> String {
        var written = ""
        for (name, text) in manifests {
            let released = try manifest(text)
            if released != text { written += "\(name)\n\(released)\n" }
        }
        guard !written.isEmpty else { return tree }
        return "\(tree):\(NIST.FIPS.`180`.SHA256.digest(written.utf8.map(Byte.init(_:))).hex)"
    }
}
