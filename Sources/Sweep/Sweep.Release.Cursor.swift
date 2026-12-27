extension Sweep.Release {
    struct Cursor {
        private(set) var rest: ArraySlice<UInt8>
        private var depth = 0

        init(_ rest: ArraySlice<UInt8>) { self.rest = rest }
    }
}

extension Sweep.Release.Cursor {
    mutating func byte() -> UInt8? { rest.popFirst() }

    mutating func take(_ word: String.UTF8View) -> Bool {
        guard rest.starts(with: word) else { return false }
        rest = rest.dropFirst(word.count)
        return true
    }

    mutating func space() {
        rest = rest.drop { $0 == UInt8(ascii: " ") || $0 == UInt8(ascii: "\n") || $0 == UInt8(ascii: "\t") }
    }

    mutating func string() {
        while let byte = byte() {
            switch byte {
            case UInt8(ascii: "\\"): _ = self.byte()
            case UInt8(ascii: "\""): return
            default: break
            }
        }
    }

    mutating func call() {
        depth = 1
        while let byte = byte() {
            switch byte {
            case UInt8(ascii: "\""):
                string()

            case UInt8(ascii: "("):
                depth += 1

            case UInt8(ascii: ")"):
                depth -= 1
                if depth == 0 { return }

            default:
                break
            }
        }
    }
}
