import Testing

@testable import AoCCore

@Suite("Support library")
struct SupportTests {
    @Test func textHelpers() {
        #expect("".lines == [])
        #expect("a\r\nb\r\n".lines == ["a", "b"])
        #expect("a\n\nb\n".lines == ["a", "", "b"])
        #expect("x -12 y 34".integers == [-12, 34])
        #expect("a b\nc".words == ["a", "b", "c"])
    }

    @Test func gridBasics() {
        let grid = Grid("ab\ncd\n")
        #expect(grid.width == 2)
        #expect(grid.height == 2)
        #expect(grid[Point(1, 1)] == "d")
        #expect(grid[Point(2, 0)] == nil)
        #expect(grid.neighbors4(of: Point(0, 0)).count == 2)
        #expect(grid.neighbors8(of: Point(0, 0)).count == 3)
        #expect(grid.positions(of: "c") == [Point(0, 1)])
        #expect(grid.text == "ab\ncd")
    }

    @Test func heapOrdering() {
        var heap = Heap<Int>(sort: <)
        for value in [5, 1, 3, 2, 4] {
            heap.insert(value)
        }
        #expect(heap.pop() == 1)
        #expect(heap.pop() == 2)
        #expect(heap.pop() == 3)
        #expect(heap.pop() == 4)
        #expect(heap.pop() == 5)
        #expect(heap.pop() == nil)

        var initialized = Heap([5, 1, 3, 2, 4], sort: <)
        #expect(initialized.pop() == 1)
        #expect(initialized.count == 4)
    }

    @Test func searchBasics() {
        let edges: [Int: [(node: Int, cost: Int)]] = [
            0: [(1, 1), (2, 4)],
            1: [(2, 1)],
            2: [(3, 1)],
        ]
        let distances = dijkstra(from: 0) { edges[$0, default: []] }
        #expect(distances[0] == 0)
        #expect(distances[1] == 1)
        #expect(distances[2] == 2)
        #expect(distances[3] == 3)

        let unweighted = bfs(from: 0) { edges[$0, default: []].map(\.node) }
        #expect(unweighted[3] == 2)
    }

    @Test func mathBasics() {
        #expect(gcd(12, 18) == 6)
        #expect(lcm(4, 6) == 12)
        #expect(modPow(2, 10, modulus: 1000) == 24)
        #expect(permutations([1, 2, 3]).count == 6)
    }
}
