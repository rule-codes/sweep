import Product_Macro

extension Sweep {
    @Memberwise
    public struct Node: Hashable, Sendable {
        public var content: String
        public var dependencies: [String]
        public var nested: [String]
        public var outside: [String]
    }
}

extension Sweep.Node {
    public init(name: String, content: String, manifests: Sweep.Manifests, organizations: [String]) {
        let owners = Set(organizations.map { $0.lowercased() })
        func names(in repositories: Set<String>) -> [String] {
            var names: Set<String> = []
            for repository in repositories {
                let parts = repository.split(separator: "/")
                if parts.count == 2, owners.contains(String(parts[0])) { names.insert(String(parts[1])) }
            }
            names.remove(name)
            return names.sorted()
        }
        self.init(
            content: content,
            dependencies: names(in: manifests.named),
            nested: names(in: manifests.tested),
            outside: manifests.named.union(manifests.tested).sorted()
        )
    }

    public func among(_ names: Set<String>, organizations: [String]) -> Self {
        let owners = Set(organizations.map { $0.lowercased() })
        return .init(
            content: content,
            dependencies: dependencies.filter(names.contains),
            nested: nested.filter(names.contains),
            outside: outside.filter { repository in
                let parts = repository.split(separator: "/").map(String.init)
                return !(parts.count == 2 && owners.contains(parts[0]) && names.contains(parts[1]))
            }
        )
    }
}
