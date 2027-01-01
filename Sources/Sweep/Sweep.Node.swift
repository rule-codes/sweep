import Git
import Git_Hosting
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
        let own = name.lowercased()
        func names(in repositories: Set<String>) -> [String] {
            var names: [String] = []
            names.reserveCapacity(repositories.count)
            for repository in repositories {
                guard let repository = Git.Repository(repository), Self.holds(organizations, repository.owner), repository.name != own else { continue }
                names.append(repository.name)
            }
            names.sortDistinct()
            return names
        }
        var outside: [String] = []
        outside.reserveCapacity(manifests.named.count + manifests.tested.count)
        outside.append(contentsOf: manifests.named)
        for repository in manifests.tested where !manifests.named.contains(repository) { outside.append(repository) }
        outside.sort()
        self.init(
            content: content,
            dependencies: names(in: manifests.named),
            nested: names(in: manifests.tested),
            outside: outside
        )
    }

    public func among(_ names: Set<String>, organizations: [String]) -> Self {
        let spelled = Dictionary(names.lazy.map { ($0.lowercased(), $0) }, uniquingKeysWith: { first, second in min(first, second) })
        func held(_ named: [String]) -> [String] {
            var held: [String] = []
            held.reserveCapacity(named.count)
            for name in named {
                if let spelling = spelled[name] ?? spelled[name.lowercased()] { held.append(spelling) }
            }
            held.sort()
            return held
        }
        var left: [String] = []
        left.reserveCapacity(outside.count)
        for address in outside {
            if let repository = Git.Repository(address), Self.holds(organizations, repository.owner), spelled[repository.name] != nil { continue }
            left.append(address)
        }
        return .init(content: content, dependencies: held(dependencies), nested: held(nested), outside: left)
    }

    private static func holds(_ organizations: [String], _ owner: Git.Hosting.Owner) -> Bool {
        organizations.contains { $0.lowercased() == owner.name }
    }
}
