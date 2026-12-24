internal import Byte
internal import NIST_FIPS_180
import Product_Macro

extension Sweep {
    @Memberwise
    public struct Release: Hashable, Sendable {
        public var version: String
        public var organization: String
    }
}

extension Sweep.Release {
    public static var measured: Self { .init(version: "0.1.0", organization: "rule-codes") }

    public var requirement: String {
        version.hasPrefix("0.") ? ".upToNextMinor(from: \"\(version)\")" : "from: \"\(version)\""
    }

    public func manifest(_ text: String) -> String {
        let bytes = Array(text.utf8)
        let call = Array(".package(".utf8)
        var output: [UInt8] = []
        output.reserveCapacity(bytes.count)
        var index = 0
        while index < bytes.count {
            guard Self.has(call, in: bytes, at: index) else {
                output.append(bytes[index])
                index += 1
                continue
            }
            let end = Self.end(ofCallAt: index + call.count, in: bytes)
            output += dependency(Array(bytes[index..<end]))
            index = end
        }
        return String(decoding: output, as: UTF8.self)
    }

    private func dependency(_ call: [UInt8]) -> [UInt8] {
        let owner = "\(organization.lowercased())/"
        guard Sweep.Manifests.repositories(namedIn: String(decoding: call, as: UTF8.self)).contains(where: { $0.hasPrefix(owner) }) else { return call }
        let label = Array("branch:".utf8)
        var index = 0
        while index < call.count {
            if call[index] == UInt8(ascii: "\"") {
                index = Self.end(ofStringAt: index + 1, in: call)
                continue
            }
            guard Self.has(label, in: call, at: index) else {
                index += 1
                continue
            }
            var value = index + label.count
            while value < call.count, call[value] == UInt8(ascii: " ") || call[value] == UInt8(ascii: "\n") || call[value] == UInt8(ascii: "\t") {
                value += 1
            }
            guard value < call.count, call[value] == UInt8(ascii: "\"") else { return call }
            let end = Self.end(ofStringAt: value + 1, in: call)
            return Array(call[..<index]) + Array(requirement.utf8) + Array(call[end...])
        }
        return call
    }

    private static func has(_ word: [UInt8], in bytes: [UInt8], at index: Int) -> Bool {
        index + word.count <= bytes.count && Array(bytes[index..<(index + word.count)]) == word
    }

    private static func end(ofStringAt start: Int, in bytes: [UInt8]) -> Int {
        var index = start
        while index < bytes.count {
            if bytes[index] == UInt8(ascii: "\\") {
                index += 2
                continue
            }
            if bytes[index] == UInt8(ascii: "\"") { return index + 1 }
            index += 1
        }
        return bytes.count
    }

    private static func end(ofCallAt start: Int, in bytes: [UInt8]) -> Int {
        var depth = 1
        var index = start
        while index < bytes.count {
            switch bytes[index] {
            case UInt8(ascii: "\""):
                index = end(ofStringAt: index + 1, in: bytes)
                continue

            case UInt8(ascii: "("):
                depth += 1

            case UInt8(ascii: ")"):
                depth -= 1
                if depth == 0 { return index + 1 }

            default:
                break
            }
            index += 1
        }
        return bytes.count
    }
}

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
