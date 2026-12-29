import JSON
import Sweep
import Testing

@Suite struct `Sweep.Timing Tests` {
    @Test func `a timing is written with the times it has alone, and read back`() throws {
        let bare = Sweep.Timing(part: "linux-1")
        #expect(try bare.json.serialize() == #"{"part":"linux-1"}"#)
        let whole = Sweep.Timing(part: "linux-1", build: 100, rounds: 2, test: 20, seconds: 130)
        #expect(try whole.json.serialize() == #"{"part":"linux-1","build_seconds":100,"rounds":2,"test_seconds":20,"seconds":130}"#)
        for timing in [bare, whole] { #expect(try Sweep.Timing(json: JSON.parse(timing.json.serialize())) == timing) }
    }
}
