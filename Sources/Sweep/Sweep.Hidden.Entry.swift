public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Hidden {
    @Coded
    @Memberwise
    public struct Entry: Hashable, Sendable {
        public var function: String
        public var sources: [String]
        public var lines: [String]
    }
}

extension Sweep.Hidden.Entry: JSON.Coded {}
