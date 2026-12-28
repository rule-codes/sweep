import Coder_Macros
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Check: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var sha: Git.Object.ID
        public var state: State
        public var detail: String
        public var measurement: Measurement? = nil
        public var owed: Owed? = nil
    }
}

extension Sweep.Check: JSON.Coded {}
