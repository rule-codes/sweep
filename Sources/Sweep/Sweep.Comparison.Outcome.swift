public import JSON

extension Sweep.Comparison {
    public enum Outcome: String, CaseIterable, Hashable, Sendable {
        case passed
        case broken
        case red
        case unchecked
    }
}

extension Sweep.Comparison.Outcome: CustomStringConvertible {
    public var description: String { rawValue }
}

extension Sweep.Comparison.Outcome: JSON.Coded {}
