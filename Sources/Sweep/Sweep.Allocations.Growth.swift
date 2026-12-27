public import Cardinal
import Coder_Macros
public import Git
import Git_JSON
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Allocations {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Growth: Hashable, Sendable {
        public var target: String
        @Named("growth") public var call: String
        public var size: Cardinal
        public var small: Cardinal
        public var large: Cardinal
        @Named("small bytes") public var light: Cardinal
        @Named("large bytes") public var heavy: Cardinal
        @Named("small instructions") public var brief: Cardinal? = nil
        @Named("large instructions") public var long: Cardinal? = nil
        public var commit: Git.Object.ID? = nil
        public var uncommitted: Bool? = nil
    }
}

extension Sweep.Allocations.Growth: JSON.Coded {}
