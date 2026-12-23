public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded
    @Memberwise
    public struct Job: Hashable, Sendable {
        public var name: String
        public var queued: String?
        public var started: String?
        public var completed: String?
        public var conclusion: String?
        public var runner: String?
        public var part: String?
    }
}

extension Sweep.Job: JSON.Coded {}
