struct Day01: Day {
    static let number = 1

    func part1(_ input: String) throws -> String {
        topThreeProduct(input, by: >)
    }

    func part2(_ input: String) throws -> String {
        topThreeProduct(input, by: <)
    }

    /// Multiplies the three values ordered by how often they occur.
    ///
    /// Ties keep first-seen order, matching Python's stable `sorted(...)`.
    private func topThreeProduct(
        _ input: String,
        by areInFrequencyOrder: (Int, Int) -> Bool
    ) -> String {
        var counts: [Int: Int] = [:]
        var firstSeen: [Int: Int] = [:]

        for (index, value) in input.integers.enumerated() {
            counts[value, default: 0] += 1
            if firstSeen[value] == nil {
                firstSeen[value] = index
            }
        }

        let topThree = counts.keys.sorted { lhs, rhs in
            if counts[lhs] == counts[rhs] {
                return firstSeen[lhs]! < firstSeen[rhs]!
            }
            return areInFrequencyOrder(counts[lhs]!, counts[rhs]!)
        }.prefix(3)

        return String(topThree.reduce(1) { $0 * $1 })
    }
}