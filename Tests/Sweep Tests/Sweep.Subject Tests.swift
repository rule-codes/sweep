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

    @Test(arguments: [
        ("https://github.com/Stack/App", ["stack/app"]),
        ("https://github.com/stack/app.git", ["stack/app"]),
        ("git@github.com:stack/app.git", ["stack/app"]),
        ("https://github.com/stack/github.com/app", []),
        ("https://github.com/stack", []),
        ("https://github.com/stack/", []),
        ("https://github.com//app", []),
        ("https://github.com/stack/a b", []),
        ("https://github.com/", []),
        ("https://example.org/stack/app", []),
    ])
    func `a repository is named by its owner and its name in an address at GitHub`(_ address: String, _ named: [String]) {
        #expect(Sweep.Manifests.repositories(namedIn: "let a = \"\(address)\"") == Set(named))
    }

    @Test func `a package does not depend on itself, and what the fleet does not hold stays outside`() {
        let manifests = Sweep.Manifests(root: [#""https://github.com/stack/app" "https://github.com/stack/base" "https://github.com/stack/gone""#], tests: nil)
        let node = Sweep.Node(name: "App", content: "a", manifests: manifests, organizations: ["Stack"])
        #expect(node.dependencies == ["base", "gone"])
        #expect(node.outside == ["stack/app", "stack/base", "stack/gone"])
        let among = node.among(["app", "base"], organizations: ["Stack"])
        #expect(among.dependencies == ["base"])
        #expect(among.outside == ["stack/gone"])
    }

    @Test func `what is not one owner and one name is no dependency and stays outside`() {
        let named: Set = ["app", "stack/", "/base", "stack/base/more", "stack/base"]
        let node = Sweep.Node(name: "app", content: "a", manifests: .init(named: named, tested: []), organizations: ["Stack"])
        #expect(node.dependencies == ["base"])
        #expect(node.among(["app", "base", "more"], organizations: ["Stack"]).outside == ["/base", "app", "stack/", "stack/base/more"])
    }

    @Test func `of two names that differ in capitals alone, the first in order is taken`() {
        let node = Sweep.Node(content: "a", dependencies: ["base"], nested: ["base"], outside: []).among(["base", "Base"], organizations: ["stack"])
        #expect(node.dependencies == ["Base"])
        #expect(node.nested == ["Base"])
    }

    @Test func `packages that depend on each other are each reached once`() throws {
        let subject = try #require(
            Sweep.Subject(
                "app",
                in: [
                    "app": .init(content: "a", dependencies: ["base"], nested: [], outside: []),
                    "base": .init(content: "b", dependencies: ["app", "middle", "gone"], nested: ["probe"], outside: ["x/b"]),
                    "middle": .init(content: "m", dependencies: ["base"], nested: [], outside: ["x/m"]),
                    "probe": .init(content: "p", dependencies: [], nested: [], outside: ["x/p"]),
                ]
            )
        )
        #expect(subject.beneath == ["base": "b", "middle": "m"])
        #expect(subject.outside == ["x/b", "x/m"])
    }

    @Test func `a subject rests on the reasons of its own package and of those beneath it, and on no other's`() throws {
        let subject = try #require(Sweep.Subject("app", in: Self.packages))
        let below = try #require(subject.beneath.keys.min())
        let bare = subject.resting(on: [:], of: "app")
        #expect(bare == subject)
        #expect(subject.resting(on: ["elsewhere": "1"], of: "app") == subject)
        let first = subject.resting(on: [below: "1"], of: "app")
        #expect(first != subject)
        #expect(subject.resting(on: [below: "2"], of: "app") != first)
        #expect(subject.resting(on: ["app": "1"], of: "app") != subject)
        #expect(first.content == subject.content)
        #expect(first.outside == subject.outside)
    }

    @Test func `a subject alone holds its own content and nothing beneath it`() throws {
        let subject = try #require(Sweep.Subject("app", in: Self.packages))
        #expect(subject.alone.content == subject.content)
        #expect(subject.alone.beneath.isEmpty)
        #expect(subject.alone.outside.isEmpty)
    }

    @Test func `the digest of reasons follows their places and code, and not their order`() {
        let (first, second) = (Sweep.Reason(place: "a", code: "1"), Sweep.Reason(place: "b", code: "2"))
        #expect(Sweep.Reason.digest(of: []) == nil)
        #expect(Sweep.Reason.digest(of: [first, second, first]) == Sweep.Reason.digest(of: [second, first]))
        #expect(Sweep.Reason.digest(of: [first]) != Sweep.Reason.digest(of: [second]))
        #expect(Sweep.Reason.digest(of: [first]) != Sweep.Reason.digest(of: [.init(place: "a", code: "2")]))
    }
}
