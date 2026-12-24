public import Cardinal
import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    // UNFROZEN: one run of a repository's build or tests; gains a field for each new fact of it
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Attempt: Hashable, Sendable {
        public var kind: Kind
        public var detail: String
        public var tests: [String]? = nil
        public var seconds: Cardinal? = nil
    }
}

extension Sweep.Attempt: JSON.Coded {}
