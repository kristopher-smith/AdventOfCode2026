struct Day02: Day {
    private let pattern = Array("roygbv")
    static let number = 2

    func part1(_ data: String) -> String {
        let program = data.trimmingCharacters(in: .whitespacesAndNewlines)
        let n = pattern.count

        var distance = 0
        var current = 0
        for waypoint in program {
            guard let target = pattern.firstIndex(of: waypoint) else {
                fatalError("Unexpected character: \(waypoint)")
            }
            // Swift's % can return negative values, so normalize to match Python's modulo.
            var step = ((target - current) % n + n) % n
            if step == 0 {
                step = n
            }

            distance += step
            current = target
        }

        return String(distance)
    }

    func part2(_ data: String) -> String {
        let program = data.trimmingCharacters(in: .whitespacesAndNewlines)
        let n = pattern.count

        var counts: [Character: Int] = [:]
        for c in pattern {
            counts[c] = program.filter { $0 == c }.count
        }

        var current = 0
        var distance = 0

        for _ in 0..<program.count {
            for d in stride(from: n, through: 1, by: -1) {
                let target = (current + d) % n
                let color = pattern[target]
                if counts[color, default: 0] > 0 {
                    counts[color]! -= 1
                    distance += d
                    current = target
                    break
                }
            }
        }

        return String(distance)
    }
}