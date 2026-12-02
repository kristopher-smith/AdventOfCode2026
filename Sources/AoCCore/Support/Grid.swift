/// A rectangular-ish character grid.
///
/// Rows shorter than the widest row are padded with spaces, so every
/// `Point` inside `0..<width, 0..<height` has a character.
public struct Grid: Sendable {
    public let width: Int
    public let height: Int
    private let cells: [Character]

    public init(_ text: String) {
        self.init(lines: text.lines)
    }

    public init(lines: [String]) {
        let width = lines.map(\.count).max() ?? 0
        self.width = width
        self.height = lines.count

        var cells: [Character] = []
        cells.reserveCapacity(width * lines.count)
        for line in lines {
            let characters = Array(line)
            cells.append(contentsOf: characters)
            if characters.count < width {
                cells.append(contentsOf: repeatElement(" ", count: width - characters.count))
            }
        }
        self.cells = cells
    }

    public init(width: Int, height: Int, fill: Character = ".") {
        self.width = width
        self.height = height
        self.cells = Array(repeating: fill, count: width * height)
    }

    public func contains(_ point: Point) -> Bool {
        point.x >= 0 && point.y >= 0 && point.x < width && point.y < height
    }

    public subscript(x: Int, y: Int) -> Character? {
        guard x >= 0, y >= 0, x < width, y < height else { return nil }
        return cells[y * width + x]
    }

    public subscript(_ point: Point) -> Character? {
        self[point.x, point.y]
    }

    public var points: [Point] {
        (0..<height).flatMap { y in
            (0..<width).map { x in Point(x, y) }
        }
    }

    public var characters: [Character] {
        cells
    }

    public var lines: [String] {
        (0..<height).map { y in
            String(cells[(y * width)..<((y + 1) * width)])
        }
    }

    public var text: String {
        lines.joined(separator: "\n")
    }

    public func row(_ y: Int) -> [Character]? {
        guard y >= 0, y < height else { return nil }
        return Array(cells[(y * width)..<((y + 1) * width)])
    }

    public func column(_ x: Int) -> [Character]? {
        guard x >= 0, x < width else { return nil }
        return (0..<height).map { cells[$0 * width + x] }
    }

    public func positions(of character: Character) -> [Point] {
        var result: [Point] = []
        for y in 0..<height {
            for x in 0..<width {
                if cells[y * width + x] == character {
                    result.append(Point(x, y))
                }
            }
        }
        return result
    }

    public func neighbors4(of point: Point) -> [Point] {
        Vector.directions4
            .map { point.moved($0) }
            .filter(contains)
    }

    public func neighbors8(of point: Point) -> [Point] {
        Vector.directions8
            .map { point.moved($0) }
            .filter(contains)
    }
}
