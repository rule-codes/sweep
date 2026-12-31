#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Sweep
    import Testing
    import Version

    extension Allocations {
        static let versions = ["standard-library-extensions": Version.Semantic(major: 0, minor: 1, patch: 0)]
        static let subject = Sweep.Subject(
            "application",
            in: ["application": Sweep.Node(content: "4b825dc642cb6eb9a060e54bf8d69288fbee4904", dependencies: [], nested: [], outside: [])]
        )!
        static let record = [Byte](
            #"{"results":[],"lint":{"results":[]},"allocations":[],"validate":[],"hops":[],"hidden":[],"readme":[],"interface":[],"coverage":[],"conformances":[],"settings":[],"measures":[],"expectations":[]}"#
                .utf8.map(Byte.init(_:))
        )

        // A name longer than 15 bytes of UTF-8, so that a copy of it is an allocation.
        static let platform = "linux-on-the-release-configuration"
        static let measured = [Sweep.Comparison.Measured(platform: platform)]
        static let beneath = ["standard-library-extensions": "4b825dc642cb6eb9a060e54bf8d69288fbee4904"]
        static let organizations = ["rule-codes"]
        static let repository = "rule-codes/standard-library-extensions"
        static let manifests = Sweep.Manifests(named: [repository], tested: [])
        static let node = Sweep.Node(content: "4b825dc6", dependencies: ["standard-library-extensions"], nested: [], outside: ["swiftlang/swift-syntax"])
        static let packages = [
            "application": node,
            "standard-library-extensions": Sweep.Node(content: "b1", dependencies: [], nested: [], outside: []),
        ]
        static let names: Set<String> = ["standard-library-extensions"]
        static let header = Sweep.Header(
            platform: "linux", run: "1", started: "", finished: "", partial: false, scope: "", tested: [], rule: "", swift: "", image: "",
            jobs: [], counts: [:], heads: [:], parts: []
        )
        static let document = Sweep.Record(header: header)

        // The reason, the one string the result holds.
        @Test func `Sweep.Comparison.Dependent.init(name:owner:measured:)`() {
            Self.record("Sweep.Comparison.Dependent.init(name:owner:measured:)", expected: 1) {
                Benchmark.consume(Sweep.Comparison.Dependent(name: "name", owner: "owner", measured: Self.measured))
            }
        }

        // The result's key, beneath and outside, and the two dictionaries put in the order of their names.
        @Test func `Sweep.Measurement.init(content:beneath:outside:compiler:machine:check:)`() {
            Self.record("Sweep.Measurement.init(content:beneath:outside:compiler:machine:check:)", expected: 5) {
                Benchmark.consume(
                    Sweep.Measurement(content: "4b825dc6", beneath: Self.beneath, outside: Self.beneath, compiler: "Swift 6.4", machine: "linux", check: "test")
                )
            }
        }

        // The result's two arrays and its dictionary of spellings, which finds each name in one step.
        @Test func `Sweep.Node.among(_:organizations:)`() {
            Self.record("Sweep.Node.among(_:organizations:)", expected: 4) {
                Benchmark.consume(Self.node.among(Self.names, organizations: Self.organizations))
            }
        }

        // The result's dependencies with the one name in them, and its repositories.
        @Test func `Sweep.Node.init(name:content:manifests:organizations:)`() {
            Self.record("Sweep.Node.init(name:content:manifests:organizations:)", expected: 3) {
                Benchmark.consume(Sweep.Node(name: "application", content: "4b825dc6", manifests: Self.manifests, organizations: Self.organizations))
            }
        }

        // The result's dictionary and array, and the list of packages still to reach.
        @Test func `Sweep.Subject.init(_:in:)`() {
            Self.record("Sweep.Subject.init(_:in:)", expected: 3) {
                Benchmark.consume(Sweep.Subject("application", in: Self.packages))
            }
        }

        // The document itself: a JSON value of an object with one list for each section.
        @Test func `Sweep.Record.json`() {
            Self.record("Sweep.Record.json", expected: 39) {
                Benchmark.consume(try? Self.document.json)
            }
        }

        // Both strings of the result, its key and its beneath.
        @Test func `Sweep.Measurement.init(of:resolved:compiler:machine:check:)`() {
            Self.record("Sweep.Measurement.init(of:resolved:compiler:machine:check:)", expected: 2) {
                Benchmark.consume(Sweep.Measurement(of: Self.subject, resolved: [:], compiler: "Swift 6.4", machine: "linux", check: "test"))
            }
        }

        // The list of the sections, and the set of those not yet read.
        @Test func `Sweep.Record.read(_:_:)`() {
            Self.record("Sweep.Record.read(_:_:)", expected: 2) {
                Benchmark.consume((try? Sweep.Record.read(Self.record.span) { _ throws(Never) in }) == nil)
            }
        }

        // The result's dictionary, and its name in lowercase.
        @Test func `Sweep.Release.init(organization:releasing:released:)`() {
            Self.record("Sweep.Release.init(organization:releasing:released:)", expected: 2) {
                Benchmark.consume(Sweep.Release(organization: "rule-codes", releasing: Self.versions, released: [:]))
            }
        }

        @Test func `Sweep.Release.requirement(_:)`() {
            Self.record("Sweep.Release.requirement(_:)", expected: 1) {
                Benchmark.consume(Sweep.Release.requirement(Version.Semantic(major: 0, minor: 1, patch: 0)))
            }
        }

        @Test func `Sweep.Release.breaks(_:in:)`() {
            Self.record("Sweep.Release.breaks(_:in:)", expected: 0) {
                Benchmark.consume(
                    Sweep.Release.breaks(Version.Semantic(major: 0, minor: 1, patch: 0), in: Version.Semantic(major: 0, minor: 2, patch: 0))
                )
            }
        }
    }
#endif
