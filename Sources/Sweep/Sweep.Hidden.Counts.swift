public import Cardinal
import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Hidden {
    @Coded
    @Memberwise
    public struct Counts: Hashable, Sendable {
        public var functions: Cardinal
        public var hidden: Cardinal
        public var unknown: Cardinal
        public var clean: Cardinal
        @Named("task local") public var local: Cardinal
        public var global: Cardinal
        public var clock: Cardinal
        public var random: Cardinal
        public var environment: Cardinal
        public var files: Cardinal
        public var network: Cardinal
        public var processes: Cardinal
    }
}

extension Sweep.Hidden.Counts: JSON.Coded {}
