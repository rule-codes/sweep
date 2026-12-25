public import JSON
import Product_Macro

extension Sweep {
    // UNFROZEN: a sweep's document; gains a list for each new check
    @Memberwise
    public struct Record: Hashable, Sendable {
        public var header: Header
        public var results: [Result] = []
        public var lint: [Lint] = []
        public var allocations: [Allocations] = []
        public var validate: [Check] = []
        public var hops: [Hops] = []
        public var hidden: [Hidden] = []
        public var readme: [Readme] = []
        public var interface: [Check] = []
        public var coverage: [Check] = []
        public var conformances: [Check] = []
        public var laws: [Check] = []
        public var settings: [Settings] = []
        public var measures: [Measures] = []
        public var expectations: [Loosening] = []
    }
}

extension Sweep.Record {
    public var json: JSON {
        .merged([header.json, .object(Section.allCases.map { ($0.description, self[$0]) })])
    }

    subscript(section: Section) -> JSON {
        switch section {
        case .results: results.json
        case .lint: Sweep.Lint.Summary(of: lint).json
        case .allocations: allocations.json
        case .validate: validate.json
        case .hops: hops.json
        case .hidden: hidden.json
        case .readme: readme.json
        case .interface: interface.json
        case .coverage: coverage.json
        case .conformances: conformances.json
        case .laws: laws.json
        case .settings: settings.json
        case .measures: measures.json
        case .expectations: expectations.json
        }
    }
}
