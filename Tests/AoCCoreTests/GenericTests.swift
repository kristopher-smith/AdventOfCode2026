import Testing

@testable import AoCCore

@Suite("Advent of Code answers")
struct AnswerTests {
    @Test("Sample answers match")
    func sampleAnswersMatch() throws {
        for day in allDays {
            let number = type(of: day).number
            let part1Key = "\(number).1"
            let part2Key = "\(number).2"

            guard sampleAnswers[part1Key] != nil || sampleAnswers[part2Key] != nil else {
                continue
            }

            let input = try Inputs.load(day: number, sample: true)

            if let expected = sampleAnswers[part1Key] {
                let actual = try day.part1(input.text)
                #expect(actual == expected, "Day \(number) part 1")
            }

            if let expected = sampleAnswers[part2Key] {
                let actual = try day.part2(input.text)
                #expect(actual == expected, "Day \(number) part 2")
            }
        }
    }

    @Test("Answer keys refer to registered days and valid parts")
    func answerKeysAreValid() {
        let registered = Set(allDays.map { type(of: $0).number })

        for key in sampleAnswers.keys {
            guard let separator = key.firstIndex(of: "."),
                  let day = Int(key[..<separator]),
                  let part = Int(key[key.index(after: separator)...]),
                  part == 1 || part == 2
            else {
                Issue.record("Malformed answer key \(key); expected \"day.part\"")
                continue
            }

            #expect(registered.contains(day), "Answer key \(key) has no registered day")
        }
    }
}
