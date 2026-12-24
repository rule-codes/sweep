public import JSON

extension Sweep.Unpassed {
    public enum Outcome: String, CaseIterable, Hashable, Sendable {
        case failed
        case skipped
        case unmeasured
    }
}

extension Sweep.Unpassed.Outcome: CustomStringConvertible {
    public var description: String { rawValue }
}

extension Sweep.Unpassed.Outcome: JSON.Coded {}
