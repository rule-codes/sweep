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
        self.init(
            named: root.reduce(into: []) { $0.formUnion(Self.repositories(namedIn: $1)) },
            tested: tests.map(Self.repositories(namedIn:)) ?? []
        )
    }

    public static func repositories(namedIn text: String) -> Set<String> {
        Set(
            text.lowercased().split(separator: "\"").compactMap { address in
                guard let host = address.firstRange(of: "github.com/") ?? address.firstRange(of: "github.com:") else { return nil }
                let path = address[host.upperBound...]
                let parts = (path.hasSuffix(".git") ? path.dropLast(4) : path).split(separator: "/", omittingEmptySubsequences: false)
                guard parts.count == 2, parts.allSatisfy({ !$0.isEmpty && !$0.contains(where: \.isWhitespace) }) else { return nil }
                return parts.joined(separator: "/")
            }
        )
    }
}
