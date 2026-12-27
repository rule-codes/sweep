import Cardinal
import Git
import Sweep
import Testing

@Suite struct `Sweep.Lint Tests` {
    static let sha = Git.Object.ID(rawValue: "000000000000000000000000000000000000000a")!

    static func read(measured: Bool = true, findings: [String: Cardinal] = [:], package: Int = 0) -> Sweep.Lint {
        .read(
            .init(
                name: "alpha",
                owner: "stack",
                sha: sha,
                measured: measured,
                source: 0,
                findings: findings,
                notes: [:],
                rules: [],
                tools: [],
                unmeasured: 0,
                reason: "",
                package: package,
                first: "",
                seconds: 1,
                sites: nil
            )
        )
    }

    static func left(package: Int?) -> Sweep.Lint {
        .left(.init(name: "beta", owner: "other", sha: sha, detail: "not fetched", package: package))
    }

    @Test func `a line names its repository and commit, read or left`() {
        for (lint, name, owner) in [(Self.read(), "alpha", "stack"), (Self.left(package: nil), "beta", "other")] {
            #expect(lint.name == name)
            #expect(lint.owner == owner)
            #expect(lint.sha == Self.sha)
        }
    }

    @Test func `a summary counts the repositories measured, every tool's findings and the packages that failed`() throws {
        let lines = [Self.read(findings: ["a": 2, "b": 3]), Self.read(measured: false, findings: ["a": 4], package: 1), Self.left(package: 0), Self.left(package: 2)]
        let summary = try Sweep.Lint.Summary(of: lines)
        #expect(summary == .init(repositories: 4, measured: 1, findings: 9, failed: 2, results: lines))
        #expect(try Sweep.Lint.Summary(of: []) == .init(repositories: 0, measured: 0, findings: 0, failed: 0, results: []))
    }

    @Test func `findings that no count can hold are refused`() throws {
        #expect(try Sweep.Lint.Summary(of: [Self.read(findings: ["a": .max]), Self.read()]).findings == .max)
        #expect(throws: Cardinal.Error.overflow) { try Sweep.Lint.Summary(of: [Self.read(findings: ["a": .max]), Self.read(findings: ["a": 1])]) }
        #expect(throws: Cardinal.Error.overflow) { try Sweep.Lint.Summary(of: [Self.read(findings: ["a": .max, "b": 1])]) }
    }
}
