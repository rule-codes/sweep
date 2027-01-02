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
            var missing = Set(Section.allCases).subtracting([.secrets, .break, .traps, .waivers, .laws, .standard])
            var place = JSON.Span.Stream.Place.first
            while failure == nil, let key = try events.member(at: &place) {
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

        case .secrets, .break, .traps, .waivers, .validate, .interface, .coverage, .conformances, .laws, .standard:
            try elements(&events) { (check: Sweep.Check) in each(.check(section, check)) }

        case .measures: try elements(&events) { (measures: Sweep.Measures) in each(.measures(measures)) }
        case .expectations: try elements(&events) { (loosening: Sweep.Loosening) in each(.loosening(loosening)) }
        }
    }

    @_lifetime(events: copy events)
    static func lint(_ events: inout JSON.Span.Stream, _ each: (Line) -> Bool) throws(JSON.Error) {
        var place = JSON.Span.Stream.Place.first
        var found = false
        while let key = try events.member(at: &place) {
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
        var index: Ordinal = .zero
        while try events.element(index) {
            do throws(JSON.Error) {
                guard each(try Element.coder.parse(&events)) else { return }
            } catch {
                throw JSON.Error(error, under: .index(Int(bitPattern: index)), at: events.position())
            }
            index = index.advance.saturating(by: .one)
        }
    }
}
