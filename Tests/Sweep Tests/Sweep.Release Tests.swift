import Sweep
import Testing

@Suite struct `Sweep.Release Tests` {
    static let manifest = #"""
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax", branch: "main"),
        """#

    @Test func `the release form names a version for the organization's packages alone`() {
        #expect(
            Sweep.Release.measured.manifest(Self.manifest) == #"""
                .package(url: "https://github.com/rule-codes/byte", .upToNextMinor(from: "0.1.0")),
                .package(url: "https://github.com/swiftlang/swift-syntax", branch: "main"),
                """#
        )
    }

    @Test func `the content is the tree, followed by a digest where a manifest is rewritten`() {
        let release = Sweep.Release.measured
        #expect(release.content(tree: "tree", manifests: [("Package.swift", "// nothing")]) == "tree")
        let rewritten = release.content(tree: "tree", manifests: [("Package.swift", Self.manifest)])
        #expect(rewritten.hasPrefix("tree:") && rewritten.count == "tree:".count + 64)
    }
}
