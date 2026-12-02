public struct Vector: Hashable, Sendable, CustomStringConvertible {
    public var dx: Int
    public var dy: Int

    public init(_ dx: Int, _ dy: Int) {
        self.dx = dx
        self.dy = dy
    }

    public static let up = Vector(0, -1)
    public static let down = Vector(0, 1)
    public static let left = Vector(-1, 0)
    public static let right = Vector(1, 0)
    public static let upLeft = Vector(-1, -1)
    public static let upRight = Vector(1, -1)
    public static let downLeft = Vector(-1, 1)
    public static let downRight = Vector(1, 1)

    public static let directions4: [Vector] = [.up, .right, .down, .left]
    public static let directions8: [Vector] = [
        .upLeft, .up, .upRight,
        .left, .right,
        .downLeft, .down, .downRight,
    ]

    public var opposite: Vector {
        Vector(-dx, -dy)
    }

    public var manhattan: Int {
        abs(dx) + abs(dy)
    }

    public var description: String {
        "(\(dx), \(dy))"
    }
}

public struct Point: Hashable, Sendable, CustomStringConvertible {
    public var x: Int
    public var y: Int

    public init(_ x: Int, _ y: Int) {
        self.x = x
        self.y = y
    }

    public static let origin = Point(0, 0)

    public var manhattan: Int {
        abs(x) + abs(y)
    }

    public func manhattan(to other: Point) -> Int {
        abs(x - other.x) + abs(y - other.y)
    }

    public func moved(_ vector: Vector) -> Point {
        Point(x + vector.dx, y + vector.dy)
    }

    public func moved(_ vector: Vector, steps: Int) -> Point {
        Point(x + vector.dx * steps, y + vector.dy * steps)
    }

    public var neighbors4: [Point] {
        Vector.directions4.map(moved)
    }

    public var neighbors8: [Point] {
        Vector.directions8.map(moved)
    }

    public var description: String {
        "(\(x), \(y))"
    }
}

public func + (lhs: Point, rhs: Vector) -> Point {
    lhs.moved(rhs)
}

public func - (lhs: Point, rhs: Vector) -> Point {
    Point(lhs.x - rhs.dx, lhs.y - rhs.dy)
}

public func - (lhs: Point, rhs: Point) -> Vector {
    Vector(lhs.x - rhs.x, lhs.y - rhs.y)
}

public func + (lhs: Vector, rhs: Vector) -> Vector {
    Vector(lhs.dx + rhs.dx, lhs.dy + rhs.dy)
}

public func - (lhs: Vector, rhs: Vector) -> Vector {
    Vector(lhs.dx - rhs.dx, lhs.dy - rhs.dy)
}
