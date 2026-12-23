public import Cardinal
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Lint {
    @Coded
    @Memberwise
    public struct Site: Hashable, Sendable {
        public var tool: String
        public var rule: String
        public var severity: String
        public var file: Git.Path
        public var line: Cardinal
        public var column: Cardinal
        public var message: String
    }
}

extension Sweep.Lint.Site: JSON.Coded {}
