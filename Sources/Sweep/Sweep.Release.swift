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
        let initial = version.phase == .initial
        var requirement = ""
        requirement.reserveCapacity(64)
        requirement += initial ? ".upToNextMinor(from: \"" : "from: \""
        requirement += version.description
        requirement += initial ? "\")" : "\""
        return requirement
    }

    public static func breaks(_ earlier: Version.Semantic, in later: Version.Semantic) -> Bool {
        later.major != earlier.major || (earlier.phase == .initial && later.minor != earlier.minor)
    }

    public func manifest(_ text: String) throws(Error) -> String {
        guard Sweep.Manifests.rest(after: ".package(", in: text[...]) != nil else { return text }
        var output: [UInt8] = []
        output.reserveCapacity(text.utf8.count)
        var cursor = Cursor(ArraySlice(text.utf8))
        while !cursor.rest.isEmpty {
            let start = cursor.rest
            if cursor.take(".package(".utf8) {
                cursor.call()
                output += try dependency(start.dropLast(cursor.rest.count))
            } else if let byte = cursor.byte() {
                output.append(byte)
            }
        }
        return String(decoding: output, as: UTF8.self)
    }

    private func dependency(_ call: ArraySlice<UInt8>) throws(Error) -> ArraySlice<UInt8> {
        let owner = "\(organization.lowercased())/"
        let named = Sweep.Manifests.repositories(namedIn: String(decoding: call, as: UTF8.self))
        guard let repository = named.lazy.filter({ $0.hasPrefix(owner) }).min() else { return call }
        var cursor = Cursor(call)
        while !cursor.rest.isEmpty {
            let start = cursor.rest
            if cursor.take("branch:".utf8) {
                cursor.space()
                guard cursor.take("\"".utf8) else { return call }
                cursor.string()
                let requirement = Self.requirement(try version(of: String(repository.dropFirst(owner.count))))
                return call.dropLast(start.count) + Array(requirement.utf8) + cursor.rest
            }
            if cursor.byte() == UInt8(ascii: "\"") { cursor.string() }
        }
        return call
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
