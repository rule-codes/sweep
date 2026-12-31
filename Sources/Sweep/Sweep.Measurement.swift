import Coder_Macros
public import JSON
import JSON_Macros
internal import NIST_FIPS_180

extension Sweep {
    @Coded
    public struct Measurement: Hashable, Sendable {
        public private(set) var key: String
        public private(set) var content: String
        public private(set) var beneath: String
        public private(set) var outside: String
        public private(set) var compiler: String
        public private(set) var machine: String
        public private(set) var check: String

        public init(key: String, content: String, beneath: String, outside: String, compiler: String, machine: String, check: String) {
            self.key = key
            self.content = content
            self.beneath = beneath
            self.outside = outside
            self.compiler = compiler
            self.machine = machine
            self.check = check
        }
    }
}

extension Sweep.Measurement: JSON.Coded {}

extension Sweep.Measurement {
    public init(
        content: String,
        beneath: [String: String],
        outside: [String: String],
        compiler: String,
        machine: String,
        check: String
    ) {
        var hasher = NIST.FIPS.`180`.SHA256.Hasher()
        for (name, value) in Self.ordered(beneath) {
            Self.add(name, to: &hasher)
            Self.add(value, to: &hasher)
        }
        let beneath = hasher.finalize().hex
        let outside = Self.written(outside)
        var key = NIST.FIPS.`180`.SHA256.Hasher()
        Self.add(content, to: &key)
        Self.add(beneath, to: &key)
        Self.add(outside, to: &key)
        Self.add(compiler, to: &key)
        Self.add(machine, to: &key)
        Self.add(check, to: &key)
        self.init(
            key: key.finalize().hex,
            content: content,
            beneath: beneath,
            outside: outside,
            compiler: compiler,
            machine: machine,
            check: check
        )
    }

    public init(of subject: Sweep.Subject, resolved: [String: String], compiler: String, machine: String, check: String) {
        self.init(
            content: subject.content,
            beneath: subject.beneath,
            outside: resolved,
            compiler: compiler,
            machine: machine,
            check: check
        )
    }

    private static func ordered(_ values: [String: String]) -> [(key: String, value: String)] {
        values.sorted { $0.key.utf8.lexicographicallyPrecedes($1.key.utf8) }
    }

    /// The values as `name@value`, separated by spaces, in the order of the names.
    private static func written(_ values: [String: String]) -> String {
        var text = ""
        text.reserveCapacity(values.reduce(0) { $0 + $1.key.utf8.count + $1.value.utf8.count + 2 })
        for (name, value) in ordered(values) {
            if !text.isEmpty { text += " " }
            text += name
            text += "@"
            text += value
        }
        return text
    }

    /// Each part is hashed behind its length, so no text can move from one part to the next.
    private static func add(_ part: String, to hasher: inout NIST.FIPS.`180`.SHA256.Hasher) {
        hasher.update(String(part.utf8.count).utf8Span.span.bytes)
        hasher.update(":".utf8Span.span.bytes)
        hasher.update(part.utf8Span.span.bytes)
    }
}
