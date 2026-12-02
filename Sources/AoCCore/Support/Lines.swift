import Foundation

public extension String {
    /// The string with `\r\n` and lone `\r` normalized to `\n`.
    var normalizedNewlines: String {
        replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
    }

    /// Lines with the file's final newline removed. Interior blank lines are kept.
    ///
    /// Mirrors Python's `str.splitlines()`, which is what the Python side uses.
    var lines: [String] {
        let text = normalizedNewlines
        guard !text.isEmpty else { return [] }

        var result = text.split(separator: "\n", omittingEmptySubsequences: false)
            .map(String.init)
        if result.last == "" {
            result.removeLast()
        }
        return result
    }

    /// Whitespace-separated tokens.
    var words: [String] {
        split(whereSeparator: \.isWhitespace).map(String.init)
    }

    /// Every signed decimal integer in the string, in order.
    var integers: [Int] {
        var result: [Int] = []
        var index = startIndex

        while index < endIndex {
            let character = self[index]

            if character == "-" {
                let digitsStart = self.index(after: index)
                guard digitsStart < endIndex, self[digitsStart].isASCIIDigit else {
                    index = digitsStart
                    continue
                }
                var end = self.index(after: digitsStart)
                while end < endIndex, self[end].isASCIIDigit {
                    end = self.index(after: end)
                }
                if let value = Int(self[index..<end]) {
                    result.append(value)
                }
                index = end
            } else if character.isASCIIDigit {
                var end = self.index(after: index)
                while end < endIndex, self[end].isASCIIDigit {
                    end = self.index(after: end)
                }
                if let value = Int(self[index..<end]) {
                    result.append(value)
                }
                index = end
            } else {
                index = self.index(after: index)
            }
        }

        return result
    }

    /// Trimmed for quick header / token comparisons.
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private extension Character {
    var isASCIIDigit: Bool {
        isASCII && isNumber
    }
}
