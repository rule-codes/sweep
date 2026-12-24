import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Result {
    @Coded
    @Memberwise
    public struct Origin: Hashable, Sendable {
        public var run: String
        public var at: String
    }
}

extension Sweep.Result.Origin: JSON.Coded {}
