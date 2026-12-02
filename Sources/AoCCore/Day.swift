/// One Advent of Code puzzle.
///
/// Days are intentionally self-contained: each file owns its parsing and its
/// types. The protocol only fixes the shape the runner and tests need.
public protocol Day: Sendable {
    static var number: Int { get }

    func part1(_ input: String) throws -> String
    func part2(_ input: String) throws -> String
}

public extension Day {
    func part2(_ input: String) throws -> String {
        throw AoCError.notImplemented
    }
}

public enum AoCError: Error, Sendable, CustomStringConvertible {
    case notImplemented
    case missingInput(day: Int, sample: Bool)
    case invalidInput(String)

    public var description: String {
        switch self {
        case .notImplemented:
            return "not implemented"
        case let .missingInput(day, sample):
            let name = sample ? "sample" : "input"
            return "missing \(name) for day \(day)"
        case let .invalidInput(message):
            return "invalid input: \(message)"
        }
    }
}
