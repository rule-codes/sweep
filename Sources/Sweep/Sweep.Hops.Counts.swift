public import Cardinal
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Hops {
    @Coded
    @Memberwise
    public struct Counts: Hashable, Sendable {
        public var functions: Cardinal
        public var switches: Cardinal
        public var spawns: Cardinal
        public var unknown: Cardinal
        public var neither: Cardinal
    }
}

extension Sweep.Hops.Counts: JSON.Coded {}
