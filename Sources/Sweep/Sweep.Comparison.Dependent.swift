import Coder_Macros
public import JSON
import JSON_Macros
import Product_Macro

extension Sweep.Comparison {
    // UNFROZEN: one package that depends on the changed one; gains a field for each new fact of it
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Dependent: Hashable, Sendable {
        public var name: String
        public var owner: String
        public var outcome: Outcome
        public var reason: String? = nil
    }
}

extension Sweep.Comparison.Dependent: JSON.Coded {}

extension Sweep.Comparison.Dependent {
    public init(name: String, owner: String, measured: [Sweep.Comparison.Measured]) {
        // The worst platform is found first without a word of why, so that only its reason is written.
        var worst: (measured: Sweep.Comparison.Measured, outcome: Sweep.Comparison.Outcome)? = nil
        var judged = false
        for each in measured {
            guard let outcome = Self.judge(each, explained: false)?.outcome else { continue }
            judged = true
            guard outcome != .passed else { continue }
            if let worst, Self.rank(worst.outcome) <= Self.rank(outcome) { continue }
            worst = (each, outcome)
        }
        if let worst {
            self.init(name: name, owner: owner, outcome: worst.outcome, reason: Self.judge(worst.measured, explained: true)?.reason)
        } else if !judged {
            self.init(name: name, owner: owner, outcome: .unchecked, reason: "no platform of it was measured")
        } else {
            self.init(name: name, owner: owner, outcome: .passed)
        }
    }

    private static func rank(_ outcome: Sweep.Comparison.Outcome) -> Int {
        switch outcome {
        case .broken: 0
        case .red: 1
        case .unchecked: 2
        case .passed: 3
        }
    }

    private static func judge(_ measured: Sweep.Comparison.Measured, explained: Bool) -> (outcome: Sweep.Comparison.Outcome, reason: String?)? {
        func said(_ outcome: Sweep.Comparison.Outcome, _ reason: @autoclosure () -> String) -> (outcome: Sweep.Comparison.Outcome, reason: String?) {
            (outcome, explained ? reason() : nil)
        }
        let platform = measured.platform
        if let after = measured.after, after.state == .green, after.proves { return (.passed, nil) }
        guard let before = measured.before else { return said(.unchecked, platform + ": no result before the change") }
        guard let after = measured.after else { return said(.unchecked, platform + ": no result after the change") }
        let nothing: (Sweep.State) -> Bool = { $0 == .offplatform || $0 == .empty }
        if nothing(before.state), nothing(after.state) { return nil }
        if before.state == .red {
            if before.unstable?.isEmpty == false { return said(.unchecked, "\(platform): a test is unstable before the change: \(before.detail)") }
            return said(.red, "\(platform): \(before.detail)")
        }
        guard before.state == .green, before.proves else {
            return said(.unchecked, "\(platform): not proven before the change (\(before.state)): \(before.detail)")
        }
        if after.state == .red, after.unstable?.isEmpty != false { return said(.broken, "\(platform): \(after.detail)") }
        return said(.unchecked, "\(platform): not proven after the change (\(after.state)): \(after.detail)")
    }
}
