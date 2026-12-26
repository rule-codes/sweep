public import Version

extension Sweep.Release {
    public enum Versions: Hashable, Sendable {
        case equal(Version.Semantic)
        case each([String: Version.Semantic])
    }
}
