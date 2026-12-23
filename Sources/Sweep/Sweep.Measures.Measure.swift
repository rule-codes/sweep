public import Cardinal
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Measures {
    @Coded
    @Memberwise
    public struct Measure: Hashable, Sendable {
        public var suite: String
        public var metric: String
        public var value: Cardinal
    }
}

extension Sweep.Measures.Measure: JSON.Coded {}
