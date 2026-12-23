public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded
    @Memberwise
    public struct Measures: Hashable, Sendable {
        public var owner: String
        public var name: String
        public var sha: Git.Object.ID
        public var measures: [Measure]
    }
}

extension Sweep.Measures: JSON.Coded {}
