public import Cardinal
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Allocations {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Count: Hashable, Sendable {
        public var target: String
        public var call: String
        public var count: Cardinal
        public var expected: Cardinal
        public var verdict: String
        public var written: String
        public var commit: Git.Object.ID? = nil
        public var uncommitted: Bool? = nil
    }
}

extension Sweep.Allocations.Count: JSON.Coded {}
