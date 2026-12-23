public import JSON

extension Sweep {
    // UNFROZEN: a new way for a repository to end joins here
    public enum State: String, CaseIterable, Hashable, Sendable {
        case green
        case red
        case excepted
        case empty
        case offplatform
        case notbuilt
        case notrun
    }
}

extension Sweep.State: CustomStringConvertible {
    public var description: String { rawValue }
}

extension Sweep.State: JSON.Coded {}
