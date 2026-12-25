import Product_Macro

extension Sweep.Comparison {
    @Memberwise
    public struct Measured: Hashable, Sendable {
        public var platform: String
        public var before: Sweep.Result? = nil
        public var after: Sweep.Result? = nil
    }
}
