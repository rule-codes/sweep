public import JSON
public import Map
import Product_Macro

extension Sweep {
    @Memberwise
    public struct Settings: Hashable, Sendable {
        public var check: Check
        public var standing: Standing? = nil
    }
}

extension Sweep.Settings: JSON.Coded {
    public static var coder: Map<JSON, Sweep.Settings, JSON.Error>.Coder<JSON.Tree> {
        JSON.Tree().map(
            to: { line throws(JSON.Error) in
                let check = try Sweep.Check(json: line)
                return Self(check: check, standing: check.state == .notrun ? nil : try Standing(json: line))
            },
            from: { settings throws(JSON.Error) in try .merged([settings.check.json, settings.standing?.json]) }
        )
    }
}
