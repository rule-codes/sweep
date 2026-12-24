internal import Byte
internal import NIST_FIPS_180

extension Sweep.Release {
    public func content(tree: String, manifests: [(name: String, text: String)]) -> String {
        var written = ""
        for (name, text) in manifests {
            let released = manifest(text)
            if released != text { written += "\(name)\n\(released)\n" }
        }
        guard !written.isEmpty else { return tree }
        return "\(tree):\(NIST.FIPS.`180`.SHA256.digest(written.utf8.map(Byte.init(_:))).hex)"
    }
}
