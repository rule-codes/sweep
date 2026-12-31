extension Swift.Array where Element == String {
    /// Sorts, and keeps each element once, in the array's own storage.
    mutating func sortDistinct() {
        sort()
        var kept = 0
        for index in indices where kept == 0 || self[index] != self[kept - 1] {
            swapAt(kept, index)
            kept += 1
        }
        removeLast(count - kept)
    }
}
