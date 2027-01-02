internal import NIST_FIPS_180
import Product_Macro

extension Sweep {
    @Memberwise
    public struct Reason: Hashable, Sendable {
        public let place: String
        public let code: String
    }
}

extension Sweep.Reason {
    public static func digest(of reasons: some Swift.Sequence<Self>) -> String? {
        let ordered = Set(reasons).sorted { first, second in
            first.place == second.place
                ? first.code.utf8.lexicographicallyPrecedes(second.code.utf8)
                : first.place.utf8.lexicographicallyPrecedes(second.place.utf8)
        }
        guard !ordered.isEmpty else { return nil }
        var hasher = NIST.FIPS.`180`.SHA256.Hasher()
        for reason in ordered {
            for part in [reason.place, reason.code] {
                hasher.update("\(part.utf8.count):".utf8Span.span.bytes)
                hasher.update(part.utf8Span.span.bytes)
            }
        }
        return hasher.finalize().hex
    }
}
