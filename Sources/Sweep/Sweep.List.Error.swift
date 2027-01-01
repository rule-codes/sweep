extension Sweep.List {
    public enum Error: Swift.Error, Hashable {
        case empty
        case twice(String)
        case row(String)
        case version(String)
    }
}

extension Sweep.List.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty: "the list names no repository"
        case .twice(let name): "the list names \(name) twice"
        case .row(let text): "the list holds a row with no repository, commit or role: \(text)"
        case .version(let text): "a version is semantic, and a package from outside is named as owner/name: \(text)"
        }
    }
}
