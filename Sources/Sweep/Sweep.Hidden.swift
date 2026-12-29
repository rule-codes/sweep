public import JSON
public import Map
import Product_Macro

extension Sweep {
    @Memberwise
    public struct Hidden: Hashable, Sendable {
        public var check: Check
        public var key: String
        public var counts: Counts? = nil
        public var entries: [Entry] = []
    }
}

extension Sweep.Hidden: JSON.Coded {
    static let listed = "entries"

    public static var coder: Map<JSON, Sweep.Hidden, JSON.Error>.Coder<JSON.Tree> {
        JSON.Tree().map(
            to: { line throws(JSON.Error) in
                let entries = line[listed]
                let line = JSON.object((line.object ?? []).filter { $0.key != listed }.map { ($0.key, $0.value) })
                let check = try Sweep.Check(json: line)
                let key = try Sweep.Key(json: line).key
                guard check.state == .green else { return Self(check: check, key: key) }
                guard !entries.isNull else { throw .missingKey(listed) }
                return Self(check: check, key: key, counts: try Counts(json: line), entries: try [Entry](json: entries))
            },
            from: { hidden throws(JSON.Error) in
                let entries = hidden.counts == nil ? nil : try JSON.object([(listed, hidden.entries.json)])
                return try .merged([hidden.check.json, Sweep.Key(key: hidden.key).json, hidden.counts?.json, entries])
            }
        )
    }
}
