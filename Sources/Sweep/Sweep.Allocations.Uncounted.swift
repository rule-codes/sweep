public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Allocations {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Uncounted: Hashable, Sendable {
        public var target: String
        public var declaration: String
        public var reason: String
        public var cause: String
        public var message: String? = nil
        public var place: String? = nil
        public var digest: String? = nil
        public var recorded: String? = nil
        public var commit: Git.Object.ID? = nil
        public var uncommitted: Bool? = nil
    }
}

extension Sweep.Allocations.Uncounted: JSON.Coded {}
