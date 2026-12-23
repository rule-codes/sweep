import Coder_Macros
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Lint {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Left: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var sha: Git.Object.ID
        public var measured: Bool = false
        public var detail: String
        @Named("first_unmeasured") public var reason: String? = nil
        @Named("package_status") public var package: Int? = nil
        @Named("package_first") public var first: String? = nil
    }
}

extension Sweep.Lint.Left: JSON.Coded {}
