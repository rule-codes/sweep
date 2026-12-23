import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded
    @Memberwise
    struct Key: Hashable, Sendable {
        var key: String
    }
}

extension Sweep.Key: JSON.Coded {}
