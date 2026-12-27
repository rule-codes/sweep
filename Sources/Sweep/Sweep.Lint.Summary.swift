public import Cardinal
import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Lint {
    @Coded
    @Memberwise
    public struct Summary: Hashable, Sendable {
        public var repositories: Cardinal
        public var measured: Cardinal
        public var findings: Cardinal
        @Named("package_failed") public var failed: Cardinal
        public var results: [Sweep.Lint]
    }
}

extension Sweep.Lint.Summary {
    public init(of results: [Sweep.Lint]) throws(Cardinal.Error) {
        var findings: Cardinal = 0
        for case .read(let reading) in results {
            for count in reading.findings.values { findings = try findings.add.exact(count) }
        }
        self.init(
            repositories: Cardinal(UInt(results.count)),
            measured: Cardinal(UInt(results.count { $0.measured })),
            findings: findings,
            failed: Cardinal(UInt(results.count { $0.failed })),
            results: results
        )
    }
}

extension Sweep.Lint {
    fileprivate var measured: Bool {
        guard case .read(let reading) = self else { return false }
        return reading.measured
    }

    fileprivate var failed: Bool {
        switch self {
        case .read(let reading): reading.package != 0
        case .left(let left): left.package != 0
        }
    }
}

extension Sweep.Lint.Summary: JSON.Coded {}
