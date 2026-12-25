public import Byte
import JSON

extension Sweep.Record {
    public static func read<Refused: Swift.Error>(
        _ bytes: borrowing Swift.Span<Byte>,
        _ each: (Line) throws(Refused) -> Void
    ) throws(Failure<Refused>) {
        var failure: Refused?
        do throws(JSON.Error) {
            var events = JSON.Span.Stream(bytes)
            var missing = Set(Section.allCases).subtracting([.laws])
            var member = false
            try events.expect(.objectStart)
            while failure == nil, let key = try key(&events, after: &member) {
                guard let section = Section(rawValue: key) else {
                    try events.skip()
                    continue
                }
                missing.remove(section)
                do throws(JSON.Error) {
                    try lines(of: section, &events) { line in
                        do throws(Refused) { try each(line) } catch { failure = error }
                        return failure == nil
                    }
                } catch {
                    throw JSON.Error(error, under: .member(key), at: events.position())
                }
            }
            if failure == nil, let section = Section.allCases.first(where: missing.contains) { throw .missingKey(section.description) }
        } catch {
            throw .document(error)
        }
        if let failure { throw .line(failure) }
    }

    @_lifetime(events: copy events)
    static func lines(of section: Section, _ events: inout JSON.Span.Stream, _ each: (Line) -> Bool) throws(JSON.Error) {
        switch section {
        case .results: try elements(&events) { (result: Sweep.Result) in each(.result(result)) }
        case .lint: try lint(&events, each)
        case .allocations: try elements(&events) { (allocations: Sweep.Allocations) in each(.allocations(allocations)) }
        case .hops: try elements(&events) { (hops: Sweep.Hops) in each(.hops(hops)) }
        case .hidden: try elements(&events) { (hidden: Sweep.Hidden) in each(.hidden(hidden)) }
        case .readme: try elements(&events) { (readme: Sweep.Readme) in each(.check(section, readme.check)) }
        case .settings: try elements(&events) { (settings: Sweep.Settings) in each(.check(section, settings.check)) }

        case .validate, .interface, .coverage, .conformances, .laws:
            try elements(&events) { (check: Sweep.Check) in each(.check(section, check)) }

        case .measures: try elements(&events) { (measures: Sweep.Measures) in each(.measures(measures)) }
        case .expectations: try elements(&events) { (loosening: Sweep.Loosening) in each(.loosening(loosening)) }
        }
    }

    @_lifetime(events: copy events)
    static func lint(_ events: inout JSON.Span.Stream, _ each: (Line) -> Bool) throws(JSON.Error) {
        var member = false
        var found = false
        try events.expect(.objectStart)
        while let key = try key(&events, after: &member) {
            guard key == Section.results.description else {
                try events.skip()
                continue
            }
            found = true
            var goes = true
            try elements(&events) { (lint: Sweep.Lint) in
                goes = each(.lint(lint))
                return goes
            }
            guard goes else { return }
        }
        guard found else { throw .missingKey(Section.results.description) }
    }

    @_lifetime(events: copy events)
    static func elements<Element: JSON.Coded>(_ events: inout JSON.Span.Stream, _ each: (Element) -> Bool) throws(JSON.Error) {
        try events.expect(.arrayStart)
        if events.peek() == UInt8(ascii: "]") { return try events.expect(.arrayEnd) }
        var index = 0
        while true {
            do throws(JSON.Error) {
                guard each(try Element.coder.parse(&events)) else { return }
            } catch {
                throw JSON.Error(error, under: .index(index), at: events.position())
            }
            index += 1
            guard let token = try events.next(), token != .arrayEnd else { return }
            guard token == .comma else {
                throw .invalidSyntax(message: "expected ',' or ']', got \(token.description)", location: events.position().location)
            }
        }
    }

    @_lifetime(events: copy events)
    static func key(_ events: inout JSON.Span.Stream, after member: inout Bool) throws(JSON.Error) -> String? {
        guard let token = try events.next(), token != .objectEnd else { return nil }
        if member {
            guard token == .comma else {
                throw .invalidSyntax(message: "expected ',' or '}', got \(token.description)", location: events.position().location)
            }
            try events.expect(.string)
        } else if token != .string {
            throw .invalidSyntax(message: "expected a key, got \(token.description)", location: events.position().location)
        }
        member = true
        let key = try events.string()
        try events.expect(.colon)
        return key
    }
}
