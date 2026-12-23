public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Settings {
    @Coded
    @Memberwise
    public struct Standing: Hashable, Sendable {
        public var described: Bool
        public var ci: String?
    }
}

extension Sweep.Settings.Standing: JSON.Coded {}
