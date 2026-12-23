public import Cardinal
import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Timing: Hashable, Sendable {
        public var part: String
        @Named("build_seconds") public var build: Cardinal? = nil
        public var rounds: Cardinal? = nil
        @Named("test_seconds") public var test: Cardinal? = nil
        public var seconds: Cardinal? = nil
    }
}

extension Sweep.Timing: JSON.Coded {}
