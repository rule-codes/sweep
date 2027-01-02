public import JSON
public import Map
import Product_Macro

extension Sweep {
    @Memberwise
    public struct Readme: Hashable, Sendable {
        public var check: Check
        public var findings: Findings? = nil
    }
}

extension Sweep.Readme: JSON.Coded {
    public static var coder: Map<JSON, Sweep.Readme, JSON.Error>.Coder<JSON.Tree> {
        JSON.Tree().map(
            to: { line throws(JSON.Error) in
                let check = try Sweep.Check(json: line)
                return Self(check: check, findings: check.state == .notrun ? nil : try Findings(json: line))
            },
            from: { readme throws(JSON.Error) in
                let refused: JSON? = readme.findings.map { _ in .object([("README-NOTICE", .number(0))]) }
                return try .merged([readme.check.json, readme.findings?.json, refused])
            }
        )
    }
}
