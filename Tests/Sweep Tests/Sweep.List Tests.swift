import Git
import Git_Hosting
import JSON
import NIST_FIPS_180
import Sweep
import Testing
import Version

@Suite struct `Sweep.List Tests` {
    static let commit = String(repeating: "a", count: 40)
    static let other = String(repeating: "b", count: 40)
    static let text = """
        [
        {"name":"byte","sha":"\(commit)","role":"row","version":"0.1.0"},
        {"name":"rule-interfaces/stripe-api","sha":"\(commit)","role":"outside"},
        {"name":"swiftlang/swift-syntax","sha":"\(other)","role":"package","version":"604.0.0"}
        ]

        """

    static func list(_ text: String) throws -> Sweep.List { try .init(json: JSON.parse(text)) }

    @Test func `a list is read and written as the same text`() throws {
        let list = try Self.list(Self.text)
        #expect(list.text == Self.text)
        #expect(list.repositories.map(\.repository) == [Git.Repository("rule-codes/byte"), Git.Repository("rule-interfaces/stripe-api")])
        #expect(list.packages.map(\.name) == ["swiftlang/swift-syntax"])
        #expect(list.entries.first?.version == Version.Semantic(major: 0, minor: 1, patch: 0))
    }

    @Test func `the digest is that of the written text, whatever the order of the rows`() throws {
        let list = try Self.list(Self.text)
        #expect(try Sweep.List(list.entries.reversed()).digest == list.digest)
        #expect(list.digest.hex == "128f61756d91ae2c48f514ffa7006e70d74882b353d04787c4e7ebc899824b99")
    }

    @Test func `another commit or another version from outside is another list`() throws {
        let list = try Self.list(Self.text)
        for changed in [Self.text.replacing("\"sha\":\"\(Self.commit)\",\"role\":\"row\"", with: "\"sha\":\"\(Self.other)\",\"role\":\"row\""), Self.text.replacing("604.0.0", with: "604.0.1")] {
            #expect(try Self.list(changed).digest != list.digest)
        }
    }

    @Test(arguments: [
        ("[]", Sweep.List.Error.empty),
        (#"[{"name":"byte","sha":"COMMIT","role":"row"},{"name":"rule-codes/Byte","sha":"COMMIT","role":"outside"}]"#, .twice("rule-codes/Byte")),
        (#"[{"name":"byte","sha":"main","role":"row"}]"#, .row(#"{"name":"byte","sha":"main","role":"row"}"#)),
    ])
    func `a list that names nothing, a repository twice or no commit is refused`(_ text: String, _ refusal: Sweep.List.Error) throws {
        let json = try JSON.parse(text.replacing("COMMIT", with: Self.commit))
        #expect(throws: refusal) { try Sweep.List(json: json) }
    }

    @Test(arguments: [#""name":"swift-syntax","role":"package""#, #""name":"byte","role":"row","version":"new""#])
    func `a package from outside has an owner, and a version is semantic`(_ members: String) throws {
        let json = try JSON.parse("[{\(members),\"sha\":\"\(Self.commit)\"}]")
        #expect(throws: Sweep.List.Error.version(try #require(json.array?.first).serialize())) { try Sweep.List(json: json) }
    }
}
