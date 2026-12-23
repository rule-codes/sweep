public import Cardinal
import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded
    @Memberwise
    public struct Part: Hashable, Sendable {
        public var id: String
        public var tested: Cardinal
        public var members: Cardinal
        public var files: Cardinal
        @Named("build_seconds") public var build: Cardinal? = nil
        public var rounds: Cardinal? = nil
        @Named("test_seconds") public var test: Cardinal? = nil
        public var seconds: Cardinal? = nil
        public var queued: String? = nil
        public var started: String? = nil
        public var completed: String? = nil
        public var conclusion: String? = nil
    }
}

extension Sweep.Part: JSON.Coded {}
