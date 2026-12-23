public import Cardinal
import Coder_Macros
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Lint {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Reading: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var sha: Git.Object.ID
        public var measured: Bool
        @Named("source_status") public var source: Int
        public var findings: [String: Cardinal]
        public var notes: [String: Cardinal]
        public var rules: [Count]
        @Named("unmeasured_tools") public var tools: [String]
        public var unmeasured: Cardinal
        @Named("first_unmeasured") public var reason: String
        @Named("package_status") public var package: Int
        @Named("package_first") public var first: String
        public var seconds: Cardinal
        public var sites: [Site]?
    }
}

extension Sweep.Lint.Reading: JSON.Coded {}
