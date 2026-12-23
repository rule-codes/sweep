public import Cardinal
import Coder_Macros
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Allocations: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var sha: Git.Object.ID
        public var state: State
        public var detail: String
        public var over: Cardinal? = nil
        @Named("to count") public var remaining: Cardinal? = nil
        public var failed: Cardinal? = nil
        public var measurement: Measurement? = nil
        public var lines: [Line]
    }
}

extension Sweep.Allocations {
    public var check: Sweep.Check { .init(name: name, owner: owner, sha: sha, state: state, detail: detail, measurement: measurement) }
}

extension Sweep.Allocations: JSON.Coded {}
