internal import Byte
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
        let beneath = Self.digest(Self.pairs(beneath).flatMap { [$0.name, $0.value] })
        let outside = Self.pairs(outside).map { "\($0.name)@\($0.value)" }.joined(separator: " ")
        self.init(
            key: Self.digest([content, beneath, outside, compiler, machine, check]),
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

    private static func pairs(_ values: [String: String]) -> [(name: String, value: String)] {
        values.map { (name: $0.key, value: $0.value) }.sorted { $0.name.utf8.lexicographicallyPrecedes($1.name.utf8) }
    }

    private static func digest(_ parts: [String]) -> String {
        let text = parts.map { "\($0.utf8.count):\($0)" }.joined()
        return NIST.FIPS.`180`.SHA256.digest(text.utf8.map(Byte.init(_:))).hex
    }
}
