public import Cardinal
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep {
    @Coded
    @Memberwise
    public struct Header: Hashable, Sendable {
        public var platform: String
        public var run: String
        public var started: String
        public var finished: String
        public var partial: Bool
        public var scope: String
        public var tested: [String]
        public var rule: String
        public var swift: String
        public var image: String
        public var jobs: [Sweep.Job]
        public var counts: [String: Cardinal]
        public var heads: [String: String]
        public var parts: [Sweep.Part]
    }
}

extension Sweep.Header: JSON.Coded {}
