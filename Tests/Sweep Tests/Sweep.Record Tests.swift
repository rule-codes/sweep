import Byte
import Cardinal
import Either
import Git
import JSON
import Sweep
import Testing

@Suite struct `Sweep.Record Tests` {
    static let sha = Git.Object.ID(rawValue: "000000000000000000000000000000000000000a")!

    static func check(_ state: Sweep.State, _ detail: String) -> Sweep.Check {
        .init(name: "alpha", owner: "stack", sha: sha, state: state, detail: detail)
    }

    static let record = Sweep.Record(
        header: .init(
            platform: "linux",
            run: "https://invented.example/runs/7",
            started: "2026-01-02T03:00:00Z",
            finished: "2026-01-02T04:05:06Z",
            partial: false,
            scope: "whole",
            tested: ["stack/alpha"],
            rule: "abc",
            swift: "Swift version 6.4",
            image: "swift:6.4",
            jobs: [.init(name: "Part (linux-1)", queued: "2026-01-02T03:00:00Z", started: nil, completed: nil, conclusion: nil, runner: nil, part: "linux-1")],
            counts: ["green": 1],
            heads: ["stack/alpha": sha.description],
            parts: [.init(id: "linux-1", tested: 1, members: 2, files: 30, build: 100, rounds: 1, test: 20)]
        ),
        results: [.init(name: "alpha", owner: "stack", sha: sha, state: .green, detail: "its tests pass", part: "linux-1", platform: "linux", tests: 4, passed: 4, testing: 1)],
        lint: [
            .read(
                .init(
                    name: "alpha",
                    owner: "stack",
                    sha: sha,
                    measured: true,
                    source: 0,
                    findings: ["swiftlint": 1],
                    notes: ["swiftlint": 0],
                    rules: [.init(tool: "swiftlint", rule: "todo", severity: "warning", findings: 1)],
                    tools: [],
                    unmeasured: 0,
                    reason: "",
                    package: 0,
                    first: "",
                    seconds: 9,
                    sites: [.init(tool: "swiftlint", rule: "todo", severity: "warning", file: Git.Path(rawValue: "Sources/A.swift")!, line: 3, column: 5, message: "m")]
                )
            ),
            .left(.init(name: "beta", owner: "stack", sha: sha, detail: "not fetched")),
        ],
        allocations: [
            .init(
                name: "alpha",
                owner: "stack",
                sha: sha,
                state: .red,
                detail: "1 over",
                over: 1,
                remaining: 1,
                failed: 0,
                lines: [
                    .count(.init(target: "A", call: "A.f()", count: 2, expected: 1, verdict: "over", written: "by hand", commit: sha)),
                    .uncounted(
                        .init(target: "A", declaration: "A.g()", reason: "generic", cause: "count by hand", place: "A g()", digest: .init(rawValue: "0123456789abcdef"), recorded: "needs a device")
                    ),
                    .growth(.init(target: "A", call: "A.h()", size: 1024, small: 1, large: 2, light: 8, heavy: 16)),
                    .growth(.init(target: "A", call: "A.j()", size: 1024, small: 0, large: 0, light: 0, heavy: 0, brief: 2_626_061, long: 10_494_989)),
                    .unmeasured(.init(target: "A", call: "A.i()", reason: "no sample value")),
                ]
            )
        ],
        validate: [check(.green, "")],
        hops: [
            .init(check: check(.green, "3 of 9"), key: "k", counts: .init(functions: 9, switches: 3, spawns: 1, unknown: 2, neither: 3)),
            .init(check: check(.notrun, "not built"), key: ""),
        ],
        hidden: [
            .init(
                check: check(.green, "4 of 9"),
                key: "k",
                counts: .init(
                    functions: 9,
                    hidden: 4,
                    unknown: 1,
                    clean: 4,
                    local: 1,
                    global: 2,
                    clock: 1,
                    random: 0,
                    environment: 0,
                    files: 0,
                    network: 0,
                    processes: 0
                ),
                entries: [.init(function: "A.now()", sources: ["clock"], lines: ["Sources/A.swift:4"])]
            )
        ],
        secrets: [check(.red, "1 step depends on a secret")],
        break: [check(.red, "1 of 9 changes is noticed by no test: Sources/A.swift:4")],
        traps: [check(.red, "1 of 4 places left: Sources/A.swift:4")],
        waivers: [check(.green, "2 places, 2 with a reason")],
        readme: [.init(check: check(.red, "README-NOTICE 1"), findings: .init(generated: 0, stale: 0, notice: 1))],
        interface: [check(.green, "41 symbols")],
        coverage: [check(.red, "3 of 40")],
        conformances: [check(.empty, "no public value type")],
        laws: [check(.red, "1 of 2 protocols have no law function")],
        standard: [check(.green, "RFC 1: 9 parts")],
        settings: [
            .init(
                check: check(.red, "tags"),
                standing: .init(described: true, ci: "standard")
            )
        ],
        measures: [.init(owner: "stack", name: "alpha", sha: sha, measures: [.init(suite: "A", metric: "compile", value: 1555)])],
        expectations: [.init(name: "alpha", owner: "stack", commit: sha, file: Git.Path(rawValue: "Tests/A.swift")!, line: 12, kind: "expectation", test: "adds", named: false)]
    )

    static let text =
        #"{"platform":"linux","run":"https://invented.example/runs/7","started":"2026-01-02T03:00:00Z","finished":"2026-01-02T04:05:06Z","partial":false,"scope":"whole","tested":["stack/alpha"],"rule":"abc","swift":"Swift version 6.4","image":"swift:6.4""#
        + #","jobs":[{"name":"Part (linux-1)","queued":"2026-01-02T03:00:00Z","started":null,"completed":null,"conclusion":null,"runner":null,"part":"linux-1"}],"counts":{"green":1},"heads":{"stack/alpha":"000000000000000000000000000000000000000a"}"#
        + #","parts":[{"id":"linux-1","tested":1,"members":2,"files":30,"build_seconds":100,"rounds":1,"test_seconds":20,"seconds":null,"queued":null,"started":null,"completed":null,"conclusion":null}]"#
        + #","results":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"green","detail":"its tests pass","part":"linux-1","platform":"linux","tests":4,"passed":4,"untested":null,"test_seconds":1,"seconds":null,"measurement":null,"origin":null,"attempts":null,"unstable":null,"unpassed":null}]"#
        + #","lint":{"repositories":2,"measured":1,"findings":1,"package_failed":1,"results":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","measured":true,"source_status":0,"findings":{"swiftlint":1},"notes":{"swiftlint":0}"#
        + #","rules":[{"tool":"swiftlint","rule":"todo","severity":"warning","findings":1}],"unmeasured_tools":[],"unmeasured":0,"first_unmeasured":"","package_status":0,"package_first":"","seconds":9"#
        + #","sites":[{"tool":"swiftlint","rule":"todo","severity":"warning","file":"Sources/A.swift","line":3,"column":5,"message":"m"}]},{"name":"beta","owner":"stack","sha":"000000000000000000000000000000000000000a","measured":false,"detail":"not fetched"}]}"#
        + #","allocations":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"red","detail":"1 over","over":1,"to count":1,"failed":0"#
        + #","lines":[{"target":"A","call":"A.f()","count":2,"expected":1,"verdict":"over","written":"by hand","commit":"000000000000000000000000000000000000000a"},{"target":"A","declaration":"A.g()","reason":"generic","cause":"count by hand","place":"A g()","digest":"0123456789abcdef","recorded":"needs a device"}"#
        + #",{"target":"A","growth":"A.h()","size":1024,"small":1,"large":2,"small bytes":8,"large bytes":16},{"target":"A","growth":"A.j()","size":1024,"small":0,"large":0,"small bytes":0,"large bytes":0,"small instructions":2626061,"large instructions":10494989},{"target":"A","unmeasured":"A.i()","reason":"no sample value"}]}]"#
        + #","validate":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"green","detail":""}]"#
        + #","hops":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"green","detail":"3 of 9","key":"k","functions":9,"switches":3,"spawns":1,"unknown":2,"neither":3}"#
        + #",{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"notrun","detail":"not built","key":""}]"#
        + #","hidden":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"green","detail":"4 of 9","key":"k","functions":9,"hidden":4,"unknown":1,"clean":4"#
        + #","task local":1,"global":2,"clock":1,"random":0,"environment":0,"files":0,"network":0,"processes":0,"entries":[{"function":"A.now()","sources":["clock"],"lines":["Sources/A.swift:4"]}]}]"#
        + #","secrets":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"red","detail":"1 step depends on a secret"}]"#
        + #","break":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"red","detail":"1 of 9 changes is noticed by no test: Sources/A.swift:4"}]"#
        + #","traps":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"red","detail":"1 of 4 places left: Sources/A.swift:4"}]"#
        + #","waivers":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"green","detail":"2 places, 2 with a reason"}]"#
        + #","readme":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"red","detail":"README-NOTICE 1","README-GENERATED":0,"README-INTERFACE-STALE":0,"README-NOTICE":1}]"#
        + #","interface":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"green","detail":"41 symbols"}],"coverage":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"red","detail":"3 of 40"}]"#
        + #","conformances":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"empty","detail":"no public value type"}]"#
        + #","laws":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"red","detail":"1 of 2 protocols have no law function"}]"#
        + #","standard":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"green","detail":"RFC 1: 9 parts"}]"#
        + #","settings":[{"name":"alpha","owner":"stack","sha":"000000000000000000000000000000000000000a","state":"red","detail":"tags","described":true,"ci":"standard"}]"#
        + #","measures":[{"owner":"stack","name":"alpha","sha":"000000000000000000000000000000000000000a","measures":[{"suite":"A","metric":"compile","value":1555}]}]"#
        + #","expectations":[{"name":"alpha","owner":"stack","commit":"000000000000000000000000000000000000000a","file":"Tests/A.swift","line":12,"kind":"expectation","test":"adds","named":false}]}"#

    static func read(_ text: String) throws(JSON.Error) -> [Sweep.Record.Line] {
        var lines: [Sweep.Record.Line] = []
        let bytes = [Byte](utf8: text)
        do throws(Sweep.Record.Failure<Never>) {
            try Sweep.Record.read(bytes.span) { (line: Sweep.Record.Line) throws(Never) in lines.append(line) }
        } catch {
            guard case .document(let failure) = error else { return lines }
            throw failure
        }
        return lines
    }

    @Test func `the record is written with these keys, so a renamed key fails here`() throws {
        #expect(try Self.record.json.serialize() == Self.text)
    }

    @Test func `what is written is read, line by line`() throws {
        let record = Self.record
        #expect(try Sweep.Header(jsonString: Self.text) == record.header)
        var lines = record.results.map(Sweep.Record.Line.result) + record.lint.map(Sweep.Record.Line.lint)
        lines += record.allocations.map(Sweep.Record.Line.allocations) + record.validate.map { .check(.validate, $0) }
        lines += record.hops.map(Sweep.Record.Line.hops) + record.hidden.map(Sweep.Record.Line.hidden)
        lines += record.secrets.map { .check(.secrets, $0) } + record.break.map { .check(.break, $0) }
        lines += record.traps.map { .check(.traps, $0) } + record.waivers.map { .check(.waivers, $0) }
        lines += record.readme.map { .check(.readme, $0.check) } + record.interface.map { .check(.interface, $0) }
        lines += record.coverage.map { .check(.coverage, $0) } + record.conformances.map { .check(.conformances, $0) }
        lines += record.laws.map { .check(.laws, $0) } + record.standard.map { .check(.standard, $0) }
        lines += record.settings.map { .check(.settings, $0.check) } + record.measures.map(Sweep.Record.Line.measures)
        lines += record.expectations.map(Sweep.Record.Line.loosening)
        #expect(try Self.read(Self.text) == lines)
    }

    @Test func `a settings line that still holds the four old fields is read`() throws {
        let line: JSON = .object([
            ("name", .string("alpha")), ("owner", .string("stack")), ("sha", .string(Self.sha.description)), ("state", .string("red")),
            ("detail", .string("tags")), ("main", .bool(true)), ("tags", .bool(false)), ("reporting", .bool(true)), ("scanning", .null),
            ("described", .bool(true)), ("ci", .string("standard")),
        ])
        #expect(try Sweep.Settings(json: line) == Self.record.settings[0])
        let old = Self.text.split(separator: #""detail":"tags","#, omittingEmptySubsequences: false).joined(separator: #""detail":"tags","main":true,"tags":false,"reporting":true,"scanning":null,"#)
        #expect(old != Self.text)
        #expect(try Self.read(old) == Self.read(Self.text))
    }

    @Test(arguments: [
        "source_status", "unmeasured_tools", "cause", "verdict", "small bytes", "switches", "task local", "sources", "README-NOTICE", "entries", "lines",
        "described", "metric", "commit", "conformances", "key",
    ])
    func `a document that lacks a key is refused with the key's name`(_ key: String) throws {
        let renamed = Self.text.split(separator: "\"\(key)\":", maxSplits: .max, omittingEmptySubsequences: false).joined(separator: "\"other\":")
        let error = try #require(throws: JSON.Error.self) { try Self.read(renamed) }
        #expect(error.cause == .missingKey(key))
    }

    @Test(arguments: [
        (Sweep.Record.Section.secrets, Self.record.secrets[0]), (.break, Self.record.break[0]), (.traps, Self.record.traps[0]), (.waivers, Self.record.waivers[0]),
        (.laws, Self.record.laws[0]), (.standard, Self.record.standard[0]),
    ])
    func `a record written before a check was measured is read, without a line of it`(_ section: Sweep.Record.Section, _ check: Sweep.Check) throws {
        let before = Self.text.replacing("\"\(section)\":", with: "\"other\":")
        #expect(before != Self.text)
        #expect(try Self.read(before) == Self.read(Self.text).filter { $0 != .check(section, check) })
    }

    @Test func `a header that lacks a key is refused with the key's name`() throws {
        let error = try #require(throws: JSON.Error.self) { try Sweep.Header(jsonString: Self.text.replacing("\"scope\":", with: "\"other\":")) }
        #expect(error.cause == .missingKey("scope"))
    }

    @Test func `a state the type does not name is refused, and a key it does not name is passed over`() throws {
        #expect(throws: JSON.Error.self) { try Self.read(Self.text.replacing("\"notrun\"", with: "\"amber\"")) }
        #expect(try Self.read(Self.text.replacing("\"validate\":", with: "\"new\":[1],\"validate\":")).count == Self.read(Self.text).count)
    }

    @Test func `a document that breaks off is refused, wherever it breaks`() throws {
        let bytes = Array(Self.text.utf8)
        for text in [Array(bytes.dropLast())] + stride(from: 0, to: bytes.count, by: 97).map({ Array(bytes.prefix($0)) }) {
            #expect(throws: JSON.Error.self) { try Self.read(String(decoding: text, as: UTF8.self)) }
        }
    }

    @Test(arguments: ["{\"hops\" 1}", "{\"hops\":[],}", "{\"hops\":[] \"hidden\":[]}", "{1:[]}", "[]", "{\"hops\":{}}", "{\"hops\":[1 2]}", "{\"lint\":[]}", "{\"lint\":{\"results\":[1]}}"])
    func `a text of another shape is refused`(_ text: String) {
        #expect(throws: JSON.Error.self) { try Self.read(text) }
    }

    @Test func `an error says in which list and at which line it stands`() throws {
        let text = Self.text.replacing(#""state":"notrun""#, with: #""state":"amber""#)
        let error = try #require(throws: JSON.Error.self) { try Self.read(text) }
        guard case .at(let path, _, _) = error else {
            Issue.record("the error names no place: \(error)")
            return
        }
        #expect(path.description == "hops[1].state")
    }

    @Test func `lists without lines are read, and keys beside the lines of the lint are passed over`() throws {
        var empty = Self.record
        empty = .init(header: empty.header)
        #expect(try Self.read(empty.json.serialize()).isEmpty)
        #expect(try Self.read(Self.text.replacing(#""lint":{"#, with: #""lint":{"new":[1],"#)) == Self.read(Self.text))
    }

    @Test func `a lint without its lines is refused by the name of what it lacks`() throws {
        let error = try #require(throws: JSON.Error.self) { try Self.read(#"{"lint":{"repositories":0}}"#) }
        #expect(error.cause == .missingKey("results"))
    }

    enum Refusal: Swift.Error, Equatable { case enough }

    @Test(arguments: [0, 1, 2, 5, 15])
    func `the reader stops at the first line that its caller refuses`(_ kept: Int) throws {
        let bytes = [Byte](utf8: Self.text)
        var lines: [Sweep.Record.Line] = []
        let failure = #expect(throws: Sweep.Record.Failure<Refusal>.self) {
            try Sweep.Record.read(bytes.span) { (line: Sweep.Record.Line) throws(Refusal) in
                guard lines.count < kept else { throw .enough }
                lines.append(line)
            }
        }
        #expect(failure == .line(.enough))
        #expect(try lines == Array(Self.read(Self.text).prefix(kept)))
    }

    @Test func `a record whose findings no count can hold is not written`() throws {
        guard case .read(var reading) = Self.record.lint[0] else { return }
        reading.findings = ["a": .max, "b": 1]
        var record = Self.record
        record.lint = [.read(reading)]
        #expect(throws: Either<Cardinal.Error, JSON.Error>.left(.overflow)) { try record.json }
    }

    @Test func `every kind of answer is written by its name`() {
        #expect(Sweep.State.allCases.map(\.description) == ["green", "red", "excepted", "empty", "offplatform", "notbuilt", "notrun"])
        #expect(Sweep.Attempt.Kind.allCases.map(\.description) == ["passed", "failed", "limit", "memory", "crashed", "machine", "network", "shared"])
        #expect(Sweep.Comparison.Outcome.allCases.map(\.description) == ["passed", "broken", "red", "unchecked"])
        #expect(Sweep.Unpassed.Outcome.allCases.map(\.description) == ["failed", "skipped", "unmeasured"])
    }

    @Test func `a check that did not run is read without the facts it would have found`() throws {
        let line = try Self.check(.notrun, "not built").json
        #expect(try Sweep.Readme(json: line) == .init(check: Self.check(.notrun, "not built")))
        #expect(try Sweep.Settings(json: line) == .init(check: Self.check(.notrun, "not built")))
        #expect(throws: JSON.Error.self) { try Sweep.Readme(json: Self.check(.green, "").json) }
        #expect(throws: JSON.Error.self) { try Sweep.Settings(json: Self.check(.green, "").json) }
    }

    @Test func `a line that is no object is refused`() {
        for line in [JSON.null, .array([]), .string("alpha")] {
            #expect(throws: JSON.Error.self) { try Sweep.Hidden(json: line) }
        }
    }

    @Test func `a line of the allocations' check gives the check alone`() {
        #expect(Self.record.allocations[0].check == Self.check(.red, "1 over"))
    }
}

extension `Sweep.Record Tests` {
    @Test(arguments: Sweep.Check.Owed.allCases)
    func `a check says why it is owed, and a check that is not owed says nothing`(owed: Sweep.Check.Owed) throws {
        var check = Self.check(.notrun, "owed")
        #expect(try check.json["owed"].isNull)
        check.owed = owed
        #expect(try Swift.String(check.json["owed"]) == owed.rawValue)
        #expect(try Sweep.Check(json: check.json) == check)
    }
}
