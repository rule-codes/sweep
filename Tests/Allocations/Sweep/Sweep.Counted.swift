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

        @Test func `Sweep.Measurement.init(of:resolved:compiler:machine:check:)`() {
            Self.record("Sweep.Measurement.init(of:resolved:compiler:machine:check:)", expected: 0) {
                Benchmark.consume(Sweep.Measurement(of: Self.subject, resolved: [:], compiler: "Swift 6.4", machine: "linux", check: "test"))
            }
        }

        @Test func `Sweep.Record.read(_:_:)`() {
            Self.record("Sweep.Record.read(_:_:)", expected: 0) {
                Benchmark.consume((try? Sweep.Record.read(Self.record.span) { _ throws(Never) in }) == nil)
            }
        }

        @Test func `Sweep.Release.init(organization:releasing:released:)`() {
            Self.record("Sweep.Release.init(organization:releasing:released:)", expected: 0) {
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
