import JSON
import Sweep
import Testing

@Suite struct `Sweep.Result Tests` {
    static func green(_ fields: String = "") throws -> Sweep.Result {
        try .init(json: JSON.parse(#"{"name":"alpha","owner":"stack","state":"green","detail":"","part":"linux-1"\#(fields)}"#))
    }

    @Test func `a green proves something only with tests that all passed or with a reason that there is none`() throws {
        #expect(try Self.green(#","tests":4,"passed":4"#).proves)
        #expect(try Self.green(#","untested":"its manifest declares no test target""#).proves)
        #expect(try !Self.green().proves)
        #expect(try !Self.green(#","tests":4"#).proves)
        #expect(try !Self.green(#","tests":4,"passed":3"#).proves)
        #expect(try !Self.green(#","tests":0,"passed":0"#).proves)
        #expect(try !Self.green(#","untested":"""#).proves)
    }

    @Test func `a result that is not green claims nothing`() throws {
        var result = try Self.green()
        result.state = .notrun
        #expect(result.proves)
    }

    @Test func `a reused result names the run and the date it came from, and one that was measured names none`() throws {
        #expect(try Self.green().origin == nil)
        let reused = try Self.green(#","origin":{"run":"run/1","at":"2026-12-24T10:00:00Z"}"#)
        #expect(reused.origin == .init(run: "run/1", at: "2026-12-24T10:00:00Z"))
        #expect(try Sweep.Result(json: reused.json) == reused)
    }
}
