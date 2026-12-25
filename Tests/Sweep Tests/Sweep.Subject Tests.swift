import Sweep
import Testing

@Suite struct `Sweep.Subject Tests` {
    static let organizations = ["stack"]

    static func node(_ name: String, _ content: String, root: [String] = [], tests: String? = nil) -> Sweep.Node {
        let manifests = Sweep.Manifests(root: root.map { #".package(url: "https://github.com/\#($0)", branch: "main")"# }, tests: tests)
        return Sweep.Node(name: name, content: content, manifests: manifests, organizations: organizations)
            .among(["app", "base", "middle", "probe"], organizations: organizations)
    }

    static let packages: [String: Sweep.Node] = [
        "app": node("app", "a", root: ["Stack/middle.git", "swiftlang/swift-syntax"], tests: #".package(url: "https://github.com/stack/probe")"#),
        "middle": node("middle", "m", root: ["stack/base", "apple/swift-log"]),
        "base": node("base", "b", root: ["stack/base"]),
        "probe": node("probe", "p"),
    ]

    @Test func `a package stands on everything its manifests and its tests reach, itself left out`() throws {
        let subject = try #require(Sweep.Subject("app", in: Self.packages))
        #expect(subject.content == "a")
        #expect(subject.beneath == ["base": "b", "middle": "m", "probe": "p"])
        #expect(subject.outside == ["apple/swift-log", "swiftlang/swift-syntax"])
    }

    @Test func `a package the graph does not hold is no subject`() {
        #expect(Sweep.Subject("missing", in: Self.packages) == nil)
    }

    @Test func `a repository written with capitals is a dependency under its own name`() {
        let manifests = Sweep.Manifests(root: [#".package(url: "https://github.com/Stack/Open-Kit", branch: "main")"#], tests: nil)
        let node = Sweep.Node(name: "app", content: "a", manifests: manifests, organizations: Self.organizations)
            .among(["app", "Open-Kit"], organizations: Self.organizations)

        #expect(node.dependencies == ["Open-Kit"])
        #expect(node.outside == [])
    }
}
