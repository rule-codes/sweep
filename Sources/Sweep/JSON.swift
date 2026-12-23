import JSON

extension JSON {
    static func merged(_ objects: [JSON?]) -> JSON {
        .object(objects.flatMap { object in (object?.object ?? []).map { ($0.key, $0.value) } })
    }
}
