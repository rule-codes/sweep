extension Sweep.List {
    public enum Role: String, Hashable, Sendable {
        case row
        case released
        case outside
        case package
    }
}
