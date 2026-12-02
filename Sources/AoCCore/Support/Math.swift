public func gcd(_ a: Int, _ b: Int) -> Int {
    var a = abs(a)
    var b = abs(b)

    while b != 0 {
        (a, b) = (b, a % b)
    }
    return a
}

public func lcm(_ a: Int, _ b: Int) -> Int {
    guard a != 0, b != 0 else { return 0 }
    return abs(a / gcd(a, b) * b)
}

public func gcd(_ values: [Int]) -> Int {
    values.reduce(0, gcd)
}

public func lcm(_ values: [Int]) -> Int {
    values.reduce(1, lcm)
}

/// Modular exponentiation. Use `Int64` at the call site when `Int` would overflow.
public func modPow<T: BinaryInteger>(_ base: T, _ exponent: T, modulus: T) -> T {
    precondition(modulus > 0, "modulus must be positive")

    var base = base % modulus
    if base < 0 {
        base += modulus
    }

    var exponent = exponent
    var result: T = 1 % modulus

    while exponent > 0 {
        if exponent & 1 == 1 {
            result = (result * base) % modulus
        }
        exponent >>= 1
        base = (base * base) % modulus
    }

    return result
}

/// All orderings, including duplicates when the input contains duplicates.
public func permutations<T>(_ elements: [T]) -> [[T]] {
    guard elements.count > 1 else { return [elements] }

    var result: [[T]] = []
    for (index, element) in elements.enumerated() {
        var rest = elements
        rest.remove(at: index)
        for permutation in permutations(rest) {
            result.append([element] + permutation)
        }
    }
    return result
}
