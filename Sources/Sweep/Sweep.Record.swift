import Cardinal
import Either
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
        public var secrets: [Check] = []
        public var `break`: [Check] = []
        public var traps: [Check] = []
        public var waivers: [Check] = []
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
        get throws(Either<Cardinal.Error, JSON.Error>) {
            let summary: Sweep.Lint.Summary
            do throws(Cardinal.Error) {
                summary = try Sweep.Lint.Summary(of: lint)
            } catch {
                throw .left(error)
            }
            do throws(JSON.Error) {
                let lists = try Section.allCases.map { section throws(JSON.Error) in (section.description, try list(of: section, lint: summary)) }
                return .merged([try header.json, .object(lists)])
            } catch {
                throw .right(error)
            }
        }
    }

    private func list(of section: Section, lint: Sweep.Lint.Summary) throws(JSON.Error) -> JSON {
        switch section {
        case .results: try results.json
        case .lint: try lint.json
        case .allocations: try allocations.json
        case .validate: try validate.json
        case .hops: try hops.json
        case .hidden: try hidden.json
        case .secrets: try secrets.json
        case .break: try `break`.json
        case .traps: try traps.json
        case .waivers: try waivers.json
        case .readme: try readme.json
        case .interface: try interface.json
        case .coverage: try coverage.json
        case .conformances: try conformances.json
        case .laws: try laws.json
        case .standard: try standard.json
        case .settings: try settings.json
        case .measures: try measures.json
        case .expectations: try expectations.json
        }
    }
}
