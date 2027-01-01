public import Git
public import Git_Hosting
public import JSON
import Product_Macro
public import Version

extension Sweep.List {
    @Memberwise
    public struct Entry: Hashable, Sendable {
        public let name: String
        public let commit: Git.Object.ID
        @Default(Sweep.List.Role.row) public let role: Sweep.List.Role
        @Default(nil) public let version: Version.Semantic?
    }
}

extension Sweep.List.Entry {
    public init(json: JSON) throws(Sweep.List.Error) {
        let name = String(json["name"])
        let parts = name.split(separator: "/", omittingEmptySubsequences: false)
        guard let commit = Git.Object.ID(rawValue: String(json["sha"])),
            let role = Sweep.List.Role(rawValue: String(json["role"])),
            (1...2).contains(parts.count), parts.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." })
        else { throw .row(json.serialize()) }
        let written = String(json["version"] as JSON?)
        let version = written.flatMap(Version.Semantic.init(parsing:))
        guard written == nil || version != nil, role != .package || parts.count == 2 else { throw .version(json.serialize()) }
        self.init(name: name, commit: commit, role: role, version: version)
    }

    public var json: JSON {
        .object(
            [("name", .string(name)), ("sha", .string(commit.description)), ("role", .string(role.rawValue))]
                + (version.map { [("version", .string($0.description))] } ?? [])
        )
    }

    public var repository: Git.Repository {
        Git.Repository(name) ?? Git.Repository(owner: Git.Hosting.Owner(name: Sweep.Release.measured.organization), name: name)
    }

    var key: String {
        guard role != .package, let slash = name.firstIndex(of: "/") else { return name.lowercased() }
        return name[name.index(after: slash)...].lowercased()
    }
}
