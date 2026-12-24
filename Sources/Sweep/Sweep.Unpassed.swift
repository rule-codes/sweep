import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    // UNFROZEN: a test that did not pass in one run; gains a field for each new fact of it
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Unpassed: Hashable, Sendable {
        public var test: String
        public var outcome: Outcome
        public var reason: String? = nil
    }
}

extension Sweep.Unpassed: JSON.Coded {}
