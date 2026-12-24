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
        let judged = measured.compactMap { each in
            Self.judge(each).map { (outcome: $0.outcome, reason: $0.reason.map { "\(each.platform): \($0)" }) }
        }
        let worst = [Sweep.Comparison.Outcome.broken, .red, .unchecked].lazy.compactMap { outcome in
            judged.first { $0.outcome == outcome }
        }.first
        if let worst {
            self.init(name: name, owner: owner, outcome: worst.outcome, reason: worst.reason)
        } else if judged.isEmpty {
            self.init(name: name, owner: owner, outcome: .unchecked, reason: "no platform of it was measured")
        } else {
            self.init(name: name, owner: owner, outcome: .passed)
        }
    }

    private static func judge(_ measured: Sweep.Comparison.Measured) -> (outcome: Sweep.Comparison.Outcome, reason: String?)? {
        guard let before = measured.before else { return (.unchecked, "no result before the change") }
        guard let after = measured.after else { return (.unchecked, "no result after the change") }
        let nothing: Set<Sweep.State> = [.offplatform, .empty]
        if nothing.contains(before.state), nothing.contains(after.state) { return nil }
        if before.state == .red {
            if before.unstable?.isEmpty == false { return (.unchecked, "a test is unstable before the change: \(before.detail)") }
            return (.red, before.detail)
        }
        guard before.state == .green, before.proves else {
            return (.unchecked, "not proven before the change (\(before.state)): \(before.detail)")
        }
        if after.state == .red, after.unstable?.isEmpty != false { return (.broken, after.detail) }
        guard after.state == .green, after.proves else {
            return (.unchecked, "not proven after the change (\(after.state)): \(after.detail)")
        }
        return (.passed, nil)
    }
}
