public import JSON

extension Sweep.Record {
    @frozen public enum Failure<Refused: Swift.Error>: Swift.Error {
        case document(JSON.Error)
        case line(Refused)
    }
}
