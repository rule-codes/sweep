public import JSON
public import Map

extension Sweep.Allocations {
    @frozen public enum Line: Hashable, Sendable {
        case count(Count)
        case uncounted(Uncounted)
        case growth(Growth)
        case unmeasured(Unmeasured)
    }
}

extension Sweep.Allocations.Line: JSON.Coded {
    public static var coder: Map<JSON, Sweep.Allocations.Line, JSON.Error>.Coder<JSON.Tree> {
        JSON.Tree().map(
            to: { line throws(JSON.Error) in
                if !line["growth"].isNull { return .growth(try .init(json: line)) }
                if !line["unmeasured"].isNull { return .unmeasured(try .init(json: line)) }
                if !line["declaration"].isNull { return .uncounted(try .init(json: line)) }
                return .count(try .init(json: line))
            },
            from: { line throws(JSON.Error) in
                switch copy line {
                case .count(let count): try count.json
                case .uncounted(let uncounted): try uncounted.json
                case .growth(let growth): try growth.json
                case .unmeasured(let unmeasured): try unmeasured.json
                }
            }
        )
    }
}
