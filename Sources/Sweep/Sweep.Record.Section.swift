extension Sweep.Record {
    // UNFROZEN: a list of the document; one joins for each new check
    public enum Section: String, CaseIterable, Hashable, Sendable {
        case results
        case lint
        case allocations
        case validate
        case hops
        case hidden
        case secrets
        case `break`
        case traps
        case waivers
        case readme
        case interface
        case coverage
        case conformances
        case laws
        case standard
        case settings
        case measures
        case expectations
    }
}

extension Sweep.Record.Section: CustomStringConvertible {
    public var description: String { rawValue }
}
