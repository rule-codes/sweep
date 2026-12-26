public import JSON

extension Sweep.Record {
    @frozen public enum Failure<Refused: Swift.Error>: Swift.Error {
        case document(JSON.Error)
        case line(Refused)
    }
}

extension Sweep.Record.Failure: Swift.Equatable where Refused: Swift.Equatable {}
extension Sweep.Record.Failure: Swift.Hashable where Refused: Swift.Hashable {}
