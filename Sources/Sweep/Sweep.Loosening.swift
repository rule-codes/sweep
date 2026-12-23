public import Cardinal
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded
    @Memberwise
    public struct Loosening: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var commit: Git.Object.ID
        public var file: Git.Path
        public var line: Cardinal
        public var kind: String
        public var test: String
        public var named: Bool
    }
}

extension Sweep.Loosening: JSON.Coded {}
