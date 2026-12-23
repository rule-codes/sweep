public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded
    @Memberwise
    public struct Check: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var sha: Git.Object.ID
        public var state: State
        public var detail: String
    }
}

extension Sweep.Check: JSON.Coded {}
