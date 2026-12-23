public import Cardinal
import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Readme {
    @Coded
    @Memberwise
    public struct Findings: Hashable, Sendable {
        @Named("README-GENERATED") public var generated: Cardinal
        @Named("README-INTERFACE-STALE") public var stale: Cardinal
        @Named("README-NOTICE") public var notice: Cardinal
    }
}

extension Sweep.Readme.Findings: JSON.Coded {}
