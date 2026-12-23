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
    public init(of results: [Sweep.Lint]) {
        self.init(repositories: Cardinal(UInt(results.count)), measured: 0, findings: 0, failed: 0, results: results)
        for result in results {
            switch result {
            case .read(let reading):
                if reading.measured { measured += 1 }
                for count in reading.findings.values { findings += count }
                if reading.package != 0 { failed += 1 }

            case .left(let left):
                if left.package != 0 { failed += 1 }
            }
        }
    }
}

extension Sweep.Lint.Summary: JSON.Coded {}
