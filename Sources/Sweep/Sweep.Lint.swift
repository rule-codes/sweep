public import Git
public import JSON
public import Map

extension Sweep {
    @frozen public enum Lint: Hashable, Sendable {
        case read(Reading)
        case left(Left)
    }
}

extension Sweep.Lint {
    public var name: String {
        switch self {
        case .read(let reading): reading.name
        case .left(let left): left.name
        }
    }

    public var owner: String {
        switch self {
        case .read(let reading): reading.owner
        case .left(let left): left.owner
        }
    }

    public var sha: Git.Object.ID {
        switch self {
        case .read(let reading): reading.sha
        case .left(let left): left.sha
        }
    }
}

extension Sweep.Lint: JSON.Coded {
    public static var coder: Map<JSON, Sweep.Lint, JSON.Error>.Coder<JSON.Tree> {
        JSON.Tree().map(
            to: { line throws(JSON.Error) in line["detail"].isNull ? .read(try Reading(json: line)) : .left(try Left(json: line)) },
            from: { lint throws(JSON.Error) in
                switch copy lint {
                case .read(let reading): try reading.json
                case .left(let left): try left.json
                }
            }
        )
    }
}
