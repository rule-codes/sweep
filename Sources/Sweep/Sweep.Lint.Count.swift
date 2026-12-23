public import Cardinal
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Lint {
    @Coded
    @Memberwise
    public struct Count: Hashable, Sendable {
        public var tool: String
        public var rule: String
        public var severity: String
        public var findings: Cardinal
    }
}

extension Sweep.Lint.Count: JSON.Coded {}
