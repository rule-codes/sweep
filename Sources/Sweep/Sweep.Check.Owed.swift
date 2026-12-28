public import JSON

extension Sweep.Check {
    public enum Owed: String, CaseIterable, Hashable, Sendable {
        case moved
        case written
    }
}

extension Sweep.Check.Owed: JSON.Coded {}
