public import JSON

extension Sweep.Allocations.Uncounted {
    public struct Digest: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension Sweep.Allocations.Uncounted.Digest: CustomStringConvertible {
    public var description: String { rawValue }
}

extension Sweep.Allocations.Uncounted.Digest: JSON.Coded {}
