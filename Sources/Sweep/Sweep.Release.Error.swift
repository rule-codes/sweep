extension Sweep.Release {
    public enum Error: Swift.Error, Hashable, Sendable {
        case missing(String)
    }
}

extension Sweep.Release.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .missing(let repository): "\(repository) has no version: it is not in the release and was never released"
        }
    }
}
