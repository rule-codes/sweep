extension Sweep.Record {
    // UNFROZEN: one line of a section; one joins for each new check
    public enum Line: Hashable, Sendable {
        case result(Sweep.Result)
        case lint(Sweep.Lint)
        case allocations(Sweep.Allocations)
        case hops(Sweep.Hops)
        case hidden(Sweep.Hidden)
        case check(Section, Sweep.Check)
        case measures(Sweep.Measures)
        case loosening(Sweep.Loosening)
    }
}
