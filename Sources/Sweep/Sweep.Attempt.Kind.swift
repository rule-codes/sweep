public import JSON

extension Sweep.Attempt {
    // UNFROZEN: a new way for an attempt to end joins here
    public enum Kind: String, CaseIterable, Hashable, Sendable {
        case passed
        case failed
        case limit
        case memory
        case crashed
        case machine
        case network
        case shared
    }
}

extension Sweep.Attempt.Kind {
    public var isOutside: Bool {
        switch self {
        case .machine, .network: true
        case .passed, .failed, .limit, .memory, .crashed, .shared: false
        }
    }
}

extension Sweep.Attempt.Kind: CustomStringConvertible {
    public var description: String { rawValue }
}

extension Sweep.Attempt.Kind: JSON.Coded {}
