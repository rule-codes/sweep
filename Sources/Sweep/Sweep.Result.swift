public import Cardinal
import Coder_Macros
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    // UNFROZEN: the result of one repository; gains a field for each new fact of its run
    @Coded
    @Memberwise
    public struct Result: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var sha: Git.Object.ID? = nil
        public var state: State
        public var detail: String
        public var part: String
        public var platform: String? = nil
        public var tests: Cardinal? = nil
        public var passed: Cardinal? = nil
        public var untested: String? = nil
        @Named("test_seconds") public var testing: Cardinal? = nil
        public var seconds: Cardinal? = nil
        public var measurement: Measurement? = nil
        public var origin: Origin? = nil
        public var attempts: [Attempt]? = nil
        public var unstable: [String]? = nil
        public var unpassed: [Unpassed]? = nil
    }
}

extension Sweep.Result: JSON.Coded {}

extension Sweep.Result {
    public var proves: Bool {
        guard state == .green else { return true }
        guard unstable?.isEmpty != false else { return false }
        if let tests, let passed, tests > 0 { return passed == tests }
        return untested?.isEmpty == false
    }
}
