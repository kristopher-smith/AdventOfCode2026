// struct Day03: Day {
//     static let number = 3
//
//     func part1(_ input: String) throws -> String {
//         // Parse with input.lines / .words / .integers, or build a Grid.
//
//     }
//
//     // Uncomment and fill in once part 2 is unlocked.
//     //
//     // func part2(_ input: String) throws -> String {
//     //     throw AoCError.notImplemented
//     // }
// }

// import Foundation

struct Day03: Day {
    static let number = 3
    public init() {}

    private struct ColPair: Hashable {
        let left: Int
        let right: Int
    }

    /// Locates trees within a mapped forest row.
    /// Takes the full string and a character, returns all indices of that character.
    func findAllIndices(_ s: String, _ char: Character) -> [Int] {
        s.enumerated().compactMap { $0.element == char ? $0.offset : nil }
    }

    public func part1(_ data: String) -> String {
        let grid = data
            .trimmingCharacters(in: .newlines)
            .components(separatedBy: .newlines)

        // Array instead of a dictionary keyed by row index, so rows stay in order.
        let treeLoc: [[Int]] = grid.map { findAllIndices($0, "#") }

        var pairs: [ColPair: [Int]] = [:]
        for (row, cols) in treeLoc.enumerated() {
            for a in 0..<cols.count {
                for b in (a + 1)..<max(cols.count, a + 1) {
                    let key = ColPair(left: cols[a], right: cols[b])
                    pairs[key, default: []].append(row)
                }
            }
        }

        var squareCount = 0
        for (key, rows) in pairs where rows.count > 1 {
            let width = key.right - key.left
            for i in 0..<rows.count {
                for j in (i + 1)..<rows.count {
                    if rows[j] - rows[i] == width {
                        squareCount += 1
                    }
                }
            }
        }

        return String(squareCount)
    }

    public func part2(_ data: String) -> String {
        // Fill in once part 2 is unlocked.
        return ""
    }
}

