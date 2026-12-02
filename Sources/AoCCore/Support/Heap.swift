/// A binary heap ordered by `sort`.
///
/// Pass a `<` closure for a min-heap and a `>` closure for a max-heap.
public struct Heap<Element> {
    private var elements: [Element]
    private let areSorted: (Element, Element) -> Bool

    public init(sort: @escaping (Element, Element) -> Bool) {
        self.elements = []
        self.areSorted = sort
    }

    public init<S: Sequence>(
        _ elements: S,
        sort: @escaping (Element, Element) -> Bool
    ) where S.Element == Element {
        self.elements = Array(elements)
        self.areSorted = sort
        for index in stride(from: self.elements.count / 2 - 1, through: 0, by: -1) {
            siftDown(from: index)
        }
    }

    public var isEmpty: Bool {
        elements.isEmpty
    }

    public var count: Int {
        elements.count
    }

    public var peek: Element? {
        elements.first
    }

    public mutating func insert(_ element: Element) {
        elements.append(element)
        siftUp(from: elements.count - 1)
    }

    @discardableResult
    public mutating func pop() -> Element? {
        guard !elements.isEmpty else { return nil }
        guard elements.count > 1 else { return elements.removeLast() }

        elements.swapAt(0, elements.count - 1)
        let result = elements.removeLast()
        siftDown(from: 0)
        return result
    }

    private mutating func siftUp(from index: Int) {
        var child = index
        var parent = (child - 1) / 2

        while child > 0, areSorted(elements[child], elements[parent]) {
            elements.swapAt(child, parent)
            child = parent
            parent = (child - 1) / 2
        }
    }

    private mutating func siftDown(from index: Int) {
        var parent = index

        while true {
            let left = parent * 2 + 1
            let right = left + 1
            var candidate = parent

            if left < elements.count, areSorted(elements[left], elements[candidate]) {
                candidate = left
            }
            if right < elements.count, areSorted(elements[right], elements[candidate]) {
                candidate = right
            }
            if candidate == parent {
                return
            }

            elements.swapAt(parent, candidate)
            parent = candidate
        }
    }
}
