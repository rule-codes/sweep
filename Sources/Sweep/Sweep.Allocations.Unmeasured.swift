import Coder_Macros
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Allocations {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Unmeasured: Hashable, Sendable {
        public var target: String
        @Named("unmeasured") public var call: String
        public var reason: String
        public var commit: Git.Object.ID? = nil
        public var uncommitted: Bool? = nil
    }
}

extension Sweep.Allocations.Unmeasured: JSON.Coded {}
