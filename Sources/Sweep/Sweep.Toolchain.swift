public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded
    @Memberwise
    public struct Toolchain: Hashable, Sendable {
        public var part: String
        public var swift: String
        public var image: String
    }
}

extension Sweep.Toolchain: JSON.Coded {}
