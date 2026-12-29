public import JSON
public import Map
import Product_Macro

extension Sweep {
    @Memberwise
    public struct Hops: Hashable, Sendable {
        public var check: Check
        public var key: String
        public var counts: Counts? = nil
    }
}

extension Sweep.Hops: JSON.Coded {
    public static var coder: Map<JSON, Sweep.Hops, JSON.Error>.Coder<JSON.Tree> {
        JSON.Tree().map(
            to: { line throws(JSON.Error) in
                let check = try Sweep.Check(json: line)
                return Self(check: check, key: try Sweep.Key(json: line).key, counts: check.state == .green ? try Counts(json: line) : nil)
            },
            from: { hops throws(JSON.Error) in try .merged([hops.check.json, Sweep.Key(key: hops.key).json, hops.counts?.json]) }
        )
    }
}
