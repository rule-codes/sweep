import Byte
public import JSON
public import NIST_FIPS_180

extension Sweep {
    public struct List: Hashable, Sendable {
        public let entries: [Entry]

        public init(_ entries: [Entry]) throws(Error) {
            guard !entries.isEmpty else { throw .empty }
            var names: Set<String> = []
            for entry in entries where !names.insert(entry.key).inserted { throw .twice(entry.name) }
            self.entries = entries.sorted { $0.name.utf8.lexicographicallyPrecedes($1.name.utf8) }
        }
    }
}

extension Sweep.List {
    public init(json: JSON) throws(Error) {
        var entries: [Entry] = []
        for row in json.array ?? [] { entries.append(try Entry(json: row)) }
        try self.init(entries)
    }

    public var text: String {
        "[\n" + entries.map { $0.json.serialize() }.joined(separator: ",\n") + "\n]\n"
    }

    public var digest: NIST.FIPS.`180`.Digest {
        NIST.FIPS.`180`.SHA256.digest(text.utf8.map(Byte.init(_:)))
    }

    public var repositories: [Entry] { entries.filter { $0.role != .package } }

    public var packages: [Entry] { entries.filter { $0.role == .package } }
}
