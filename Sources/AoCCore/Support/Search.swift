/// Breadth-first search returning the shortest number of steps to each node.
public func bfs<Node: Hashable>(
    from start: Node,
    neighbors: (Node) -> [Node]
) -> [Node: Int] {
    bfs(from: [start], neighbors: neighbors)
}

/// Multi-source BFS. Every start has distance zero.
public func bfs<Node: Hashable>(
    from starts: [Node],
    neighbors: (Node) -> [Node]
) -> [Node: Int] {
    var distances: [Node: Int] = [:]
    var queue: [Node] = []
    queue.reserveCapacity(starts.count)

    for start in starts where distances[start] == nil {
        distances[start] = 0
        queue.append(start)
    }

    var head = 0
    while head < queue.count {
        let node = queue[head]
        head += 1
        let distance = distances[node, default: 0]

        for next in neighbors(node) where distances[next] == nil {
            distances[next] = distance + 1
            queue.append(next)
        }
    }

    return distances
}

/// Dijkstra's algorithm for non-negative edge costs.
public func dijkstra<Node: Hashable, Cost: Comparable & AdditiveArithmetic>(
    from start: Node,
    neighbors: (Node) -> [(node: Node, cost: Cost)]
) -> [Node: Cost] {
    var distances: [Node: Cost] = [start: .zero]
    var heap = Heap<(node: Node, cost: Cost)>(sort: { $0.cost < $1.cost })
    heap.insert((node: start, cost: .zero))

    while let (node, cost) = heap.pop() {
        // A stale heap entry: we already found something cheaper.
        if let known = distances[node], known < cost {
            continue
        }

        for edge in neighbors(node) {
            let candidate = cost + edge.cost
            if distances[edge.node].map({ candidate < $0 }) ?? true {
                distances[edge.node] = candidate
                heap.insert((node: edge.node, cost: candidate))
            }
        }
    }

    return distances
}
