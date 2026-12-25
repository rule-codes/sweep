import Coder_Macros
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    // UNFROZEN: what a change did to the packages that depend on the changed one; gains a field for each new fact
    @Coded
    @Memberwise
    public struct Comparison: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var before: Git.Object.ID
        public var after: Git.Object.ID
        public var dependents: [Dependent]
    }
}

extension Sweep.Comparison: JSON.Coded {}

extension Sweep.Comparison {
    public var passed: Bool { dependents.allSatisfy { $0.outcome == .passed } }
}
