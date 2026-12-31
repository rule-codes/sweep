extension Sweep {
    public struct Subject: Hashable, Sendable {
        public let content: String
        public let beneath: [String: String]
        public let outside: [String]
    }
}

extension Sweep.Subject {
    public init?(_ name: String, in packages: [String: Sweep.Node]) {
        guard let node = packages[name] else { return nil }
        var beneath: [String: String] = [:]
        var outside = node.outside
        var next = node.dependencies
        next.append(contentsOf: node.nested)
        while let each = next.popLast() {
            guard each != name, beneath[each] == nil, let reached = packages[each] else { continue }
            beneath[each] = reached.content
            outside.append(contentsOf: reached.outside)
            next.append(contentsOf: reached.dependencies)
        }
        outside.sortDistinct()
        self.init(content: node.content, beneath: beneath, outside: outside)
    }
}
