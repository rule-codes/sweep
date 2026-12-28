import Git
import JSON
import Sweep
import Testing

@Suite struct `Sweep.Comparison Tests` {
    static func result(_ state: Sweep.State, _ fields: String = "") throws -> Sweep.Result {
        try .init(json: JSON.parse(#"{"name":"app","owner":"stack","state":"\#(state)","detail":"d","part":"linux-1"\#(fields)}"#))
    }

    static func green() throws -> Sweep.Result {
        try result(.green, #","tests":4,"passed":4"#)
    }

    static func dependent(_ before: Sweep.Result?, _ after: Sweep.Result?) -> Sweep.Comparison.Dependent {
        .init(name: "app", owner: "stack", measured: [.init(platform: "linux", before: before, after: after)])
    }

    @Test func `a dependent that is green before and after passed`() throws {
        #expect(try Self.dependent(Self.green(), Self.green()) == .init(name: "app", owner: "stack", outcome: .passed))
    }

    @Test func `a dependent that is green before and red after is broken by the change`() throws {
        let dependent = try Self.dependent(Self.green(), Self.result(.red))
        #expect(dependent.outcome == .broken)
        #expect(dependent.reason == "linux: d")
    }

    @Test func `a dependent that is red before and not green after is red`() throws {
        #expect(try Self.dependent(Self.result(.red), Self.result(.red)).outcome == .red)
        #expect(try Self.dependent(Self.result(.red), Self.result(.notbuilt)).outcome == .red)
    }

    @Test func `a dependent that is green after passed, whatever it was before`() throws {
        let unstable = try Self.result(.red, #","unstable":["A/b()"]"#)
        #expect(try Self.dependent(nil, Self.green()).outcome == .passed)
        #expect(try Self.dependent(unstable, Self.green()).outcome == .passed)
        for state in [Sweep.State.red, .notbuilt, .notrun, .excepted, .offplatform] {
            #expect(try Self.dependent(Self.result(state), Self.green()).outcome == .passed)
        }
    }

    @Test func `what was not measured or not proven is not checked`() throws {
        #expect(try Self.dependent(nil, Self.result(.green)).outcome == .unchecked)
        #expect(try Self.dependent(Self.green(), nil).outcome == .unchecked)
        for state in [Sweep.State.notbuilt, .notrun, .excepted] {
            #expect(try Self.dependent(Self.result(state), Self.result(.red)).outcome == .unchecked)
            #expect(try Self.dependent(Self.green(), Self.result(state)).outcome == .unchecked)
        }
        #expect(try Self.dependent(Self.green(), Self.result(.green)).outcome == .unchecked)
        let unstable = try Self.result(.red, #","unstable":["A/b()"]"#)
        #expect(try Self.dependent(Self.green(), unstable).outcome == .unchecked)
        #expect(try Self.dependent(unstable, Self.result(.red)).outcome == .unchecked)
        #expect(Sweep.Comparison.Dependent(name: "app", owner: "stack", measured: []).outcome == .unchecked)
    }

    @Test func `a dependent that is not checked says why`() throws {
        let green = try Self.green()
        let red = try Self.result(.red)
        #expect(Self.dependent(nil, red).reason == "linux: no result before the change")
        #expect(Self.dependent(green, nil).reason == "linux: no result after the change")
        #expect(try Self.dependent(Self.result(.notrun), red).reason == "linux: not proven before the change (notrun): d")
        #expect(try Self.dependent(green, Self.result(.notbuilt)).reason == "linux: not proven after the change (notbuilt): d")
        #expect(try Self.dependent(Self.result(.red, #","unstable":["A/b()"]"#), red).reason == "linux: a test is unstable before the change: d")
        let off = try Self.result(.empty)
        #expect(Self.dependent(off, off).reason == "no platform of it was measured")
    }

    @Test func `the worst platform decides, and a platform with nothing to judge does not count`() throws {
        let green = try Self.green()
        let off = try Self.result(.offplatform)
        let passed = Sweep.Comparison.Dependent(
            name: "app",
            owner: "stack",
            measured: [.init(platform: "linux", before: green, after: green), .init(platform: "windows", before: off, after: off)]
        )
        #expect(passed.outcome == .passed)
        let broken = try Sweep.Comparison.Dependent(
            name: "app",
            owner: "stack",
            measured: [
                .init(platform: "linux", before: Self.result(.red), after: Self.result(.red)),
                .init(platform: "macos", before: green, after: Self.result(.red)),
            ]
        )
        #expect(broken.outcome == .broken)
        #expect(broken.reason == "macos: d")
        #expect(Self.dependent(off, off).outcome == .unchecked)
    }

    static func comparison(_ outcomes: [Sweep.Comparison.Outcome]) throws -> Sweep.Comparison {
        .init(
            name: "base",
            owner: "stack",
            before: try #require(Git.Object.ID(rawValue: String(repeating: "a", count: 40))),
            after: try #require(Git.Object.ID(rawValue: String(repeating: "b", count: 40))),
            dependents: outcomes.map { .init(name: "app", owner: "stack", outcome: $0) }
        )
    }

    @Test func `the whole passed only when every dependent passed`() throws {
        #expect(try Self.comparison([]).passed)
        #expect(try Self.comparison([.passed, .passed]).passed)
        for outcome in [Sweep.Comparison.Outcome.broken, .red, .unchecked] {
            #expect(try !Self.comparison([.passed, outcome]).passed)
        }
    }

    @Test func `a comparison is read back as it was written`() throws {
        var comparison = try Self.comparison([.passed, .broken])
        comparison.dependents[1].reason = "linux: d"
        #expect(try Sweep.Comparison(json: JSON.parse(comparison.json.serialize())) == comparison)
    }
}
