import Sweep
import Testing

@Suite struct `Sweep.Allocations.Uncounted.Digest Tests` {
    @Test func `a digest is described by its text`() {
        #expect(Sweep.Allocations.Uncounted.Digest(rawValue: "0123456789abcdef").description == "0123456789abcdef")
    }
}
