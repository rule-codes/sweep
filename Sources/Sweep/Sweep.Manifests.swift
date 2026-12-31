import Product_Macro

extension Sweep {
    @Memberwise
    public struct Manifests: Hashable, Sendable {
        public var named: Set<String>
        public var tested: Set<String>
    }
}

extension Sweep.Manifests {
    public init(root: [String], tests: String?) {
        var named: Set<String> = []
        for text in root { Self.insert(namedIn: text, into: &named) }
        var tested: Set<String> = []
        if let tests { Self.insert(namedIn: tests, into: &tested) }
        self.init(named: named, tested: tested)
    }

    public static func repositories(namedIn text: String) -> Set<String> {
        var repositories: Set<String> = []
        insert(namedIn: text, into: &repositories)
        return repositories
    }

    /// The `owner` and the `name` of a repository written `owner/name`, without copying either.
    static func parts(of repository: Substring) -> (owner: Substring, name: Substring)? {
        guard let slash = repository.utf8.firstIndex(of: UInt8(ascii: "/")) else { return nil }
        let owner = repository[..<slash]
        let name = repository[slash...].dropFirst()
        guard !owner.isEmpty, !name.isEmpty, !name.utf8.contains(UInt8(ascii: "/")) else { return nil }
        return (owner, name)
    }

    /// What follows the first `prefix` in `text`.
    static func rest(after prefix: String, in text: Substring) -> Substring? {
        var rest = text.utf8
        while !rest.isEmpty {
            if rest.starts(with: prefix.utf8) { return Substring(rest.dropFirst(prefix.utf8.count)) }
            rest = rest.dropFirst()
        }
        return nil
    }

    private static func insert(namedIn text: String, into repositories: inout Set<String>) {
        let lowered = text.lowercased()
        var unread = lowered[...]
        while !unread.isEmpty {
            let end = unread.utf8.firstIndex(of: UInt8(ascii: "\"")) ?? unread.endIndex
            let address = unread[..<end]
            unread = unread[end...].dropFirst()
            guard let path = rest(after: "github.com/", in: address) ?? rest(after: "github.com:", in: address) else { continue }
            let repository = path.hasSuffix(".git") ? path.dropLast(4) : path
            guard parts(of: repository) != nil, !repository.contains(where: \.isWhitespace) else { continue }
            repositories.insert(String(repository))
        }
    }
}
