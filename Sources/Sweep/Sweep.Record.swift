import Cardinal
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
        public var standard: [Check] = []
        public var settings: [Settings] = []
        public var measures: [Measures] = []
        public var expectations: [Loosening] = []
    }
}

extension Sweep.Record {
    public var json: JSON {
        get throws(Cardinal.Error) {
            let lists = try Section.allCases.map { section throws(Cardinal.Error) in (section.description, try list(of: section)) }
            return .merged([header.json, .object(lists)])
        }
    }

    private func list(of section: Section) throws(Cardinal.Error) -> JSON {
        switch section {
        case .results: results.json
        case .lint: try Sweep.Lint.Summary(of: lint).json
        case .allocations: allocations.json
        case .validate: validate.json
        case .hops: hops.json
        case .hidden: hidden.json
        case .readme: readme.json
        case .interface: interface.json
        case .coverage: coverage.json
        case .conformances: conformances.json
        case .laws: laws.json
        case .standard: standard.json
        case .settings: settings.json
        case .measures: measures.json
        case .expectations: expectations.json
        }
    }
}
