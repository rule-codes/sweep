import Sweep
import Testing
import Version

@Suite struct `Sweep.Release Tests` {
    static let manifest = #"""
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax", branch: "main"),
        """#

    @Test func `the release form names a version for the organization's packages alone`() throws {
        #expect(
            try Sweep.Release.measured.manifest(Self.manifest) == #"""
                .package(url: "https://github.com/rule-codes/byte", .upToNextMinor(from: "0.1.0")),
                .package(url: "https://github.com/swiftlang/swift-syntax", branch: "main"),
                """#
        )
    }

    @Test func `the content is the tree, followed by a digest where a manifest is rewritten`() throws {
        let release = Sweep.Release.measured
        #expect(try release.content(tree: "tree", manifests: [("Package.swift", "// nothing")]) == "tree")
        let rewritten = try release.content(tree: "tree", manifests: [("Package.swift", Self.manifest)])
        #expect(rewritten.hasPrefix("tree:") && rewritten.count == "tree:".count + 64)
    }

    @Test func `the first release keeps its measurement key`() throws {
        #expect(
            try Sweep.Release.measured.content(tree: "tree", manifests: [("Package.swift", Self.manifest)])
                == "tree:52abc13435220342a129d1bbc4dffb8a7c2794cdd33c0fed86d302fb0369d9de"
        )
    }

    static let first = Version.Semantic(major: 0, minor: 1, patch: 0)
    static let repair = Version.Semantic(major: 0, minor: 1, patch: 1)
    static let taking = #"""
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/Text.git", branch: "main", traits: ["Byte"]),
        """#

    @Test func `the first release is the release in which every version is equal`() throws {
        let each = Sweep.Release(organization: "rule-codes", releasing: ["byte": Self.first, "text": Self.first], released: [:])
        for manifest in [Self.manifest, Self.taking] {
            #expect(try each.manifest(manifest) == Sweep.Release.measured.manifest(manifest))
            #expect(
                try each.content(tree: "tree", manifests: [("Package.swift", manifest)])
                    == Sweep.Release.measured.content(tree: "tree", manifests: [("Package.swift", manifest)])
            )
        }
    }

    @Test func `a release of one package names its version, and the newest released version of the others`() throws {
        let release = Sweep.Release(organization: "rule-codes", releasing: ["text": Self.repair], released: ["byte": Self.first, "Text": Self.first])
        #expect(
            try release.manifest(Self.taking) == #"""
                .package(url: "https://github.com/rule-codes/byte", .upToNextMinor(from: "0.1.0")),
                .package(url: "https://github.com/rule-codes/Text.git", .upToNextMinor(from: "0.1.1"), traits: ["Byte"]),
                """#
        )
    }

    @Test func `a dependency without a version is refused by name, and only where the manifest takes it`() throws {
        let release = Sweep.Release(organization: "rule-codes", releasing: ["byte": Self.repair], released: [:])
        #expect(throws: Sweep.Release.Error.missing("rule-codes/text")) { try release.manifest(Self.taking) }
        #expect(throws: Sweep.Release.Error.missing("rule-codes/text")) {
            try release.content(tree: "tree", manifests: [("Package.swift", Self.taking)])
        }
        #expect(try release.manifest(Self.manifest).contains(#".upToNextMinor(from: "0.1.1")"#))
    }

    @Test func `the release form of a release form is itself`() throws {
        let release = Sweep.Release(organization: "rule-codes", releasing: ["text": .init(major: 1, minor: 2, patch: 0)], released: ["byte": Self.first])
        let once = try release.manifest(Self.taking)
        #expect(once.contains(#"Text.git", from: "1.2.0", traits"#))
        #expect(try release.manifest(once) == once)
        #expect(try release.manifest(Self.taking) == once)
    }

    @Test func `a new minor breaks below 1.0.0, and from there only a new major does`() {
        let stable = Version.Semantic(major: 1, minor: 0, patch: 0)
        #expect(!Sweep.Release.breaks(Self.first, in: Self.repair))
        #expect(Sweep.Release.breaks(Self.first, in: .init(major: 0, minor: 2, patch: 0)))
        #expect(Sweep.Release.breaks(Self.first, in: stable))
        #expect(!Sweep.Release.breaks(stable, in: .init(major: 1, minor: 1, patch: 0)))
        #expect(Sweep.Release.breaks(stable, in: .init(major: 2, minor: 0, patch: 0)))
    }
}
