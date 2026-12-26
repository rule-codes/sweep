import JSON
import Sweep
import Testing

@Suite struct `Sweep.Measurement Tests` {
    static func measurement(
        content: String = "tree",
        beneath: [String: String] = ["beta": "b1", "gamma": "c1"],
        outside: [String: String] = ["swiftlang/swift-syntax": "604"],
        compiler: String = "Swift version 6.4.4",
        machine: String = "swift@sha256:0a",
        check: String = "linux 1f"
    ) -> Sweep.Measurement {
        .init(content: content, beneath: beneath, outside: outside, compiler: compiler, machine: machine, check: check)
    }

    @Test(
        arguments: [
            measurement(content: "other"),
            measurement(beneath: ["beta": "b2", "gamma": "c1"]),
            measurement(beneath: ["beta": "b1"]),
            measurement(outside: ["swiftlang/swift-syntax": "605"]),
            measurement(compiler: "Swift version 6.4.5"),
            measurement(machine: "swift@sha256:0b"),
            measurement(check: "linux 2f"),
        ]
    )
    func `another value of any part gives another key`(_ other: Sweep.Measurement) {
        #expect(other.key != Self.measurement().key)
    }

    @Test func `the same parts give the same key on every machine`() {
        #expect(Self.measurement().key == "f3c7dd3e42fa18ecea75c1d6d6a5fe7b25f19d151f018f2ec35261d7e9fb963a")
        #expect(Self.measurement(beneath: ["gamma": "c1", "beta": "b1"]) == Self.measurement())
    }

    @Test func `a subject is measured by its content, what lies beneath it and what was resolved for it`() throws {
        let packages = [
            "app": Sweep.Node(content: "tree", dependencies: ["beta", "gamma"], nested: [], outside: ["swiftlang/swift-syntax"]),
            "beta": Sweep.Node(content: "b1", dependencies: [], nested: [], outside: []),
            "gamma": Sweep.Node(content: "c1", dependencies: [], nested: [], outside: []),
        ]
        let subject = try #require(Sweep.Subject("app", in: packages))
        let measured = Sweep.Measurement(
            of: subject,
            resolved: ["swiftlang/swift-syntax": "604"],
            compiler: "Swift version 6.4.4",
            machine: "swift@sha256:0a",
            check: "linux 1f"
        )
        #expect(measured == Self.measurement())
    }

    @Test func `text that moves from one part to the next gives another key`() {
        #expect(Self.measurement(compiler: "ab", machine: "c").key != Self.measurement(compiler: "a", machine: "bc").key)
    }

    @Test func `a check and the counts made from it keep the measurement`() throws {
        let measured = Self.measurement()
        let line = #"{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"notrun","detail":"","key":"k","lines":[]}"#
        var hops = try Sweep.Hops(json: JSON.parse(line))
        #expect(hops.check.measurement == nil)
        hops.check.measurement = measured
        #expect(try Sweep.Hops(json: hops.json) == hops)
        var hidden = try Sweep.Hidden(json: JSON.parse(line))
        hidden.check.measurement = measured
        #expect(try Sweep.Hidden(json: hidden.json) == hidden)
        var allocations = try Sweep.Allocations(json: JSON.parse(line))
        allocations.measurement = measured
        #expect(try Sweep.Allocations(json: allocations.json).check.measurement == measured)
    }
}
